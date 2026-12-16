# Checkov IaC Security Assessment (Before & After)

- **Tool:** Checkov `v3.4.14` (Prisma Cloud)
- **Target Directory:** `infrastructure/terraform/`
- **Framework:** Terraform (`aws`)
- **Evidence Files:**
  - Before: `security-reports/checkov/before-report.txt`, `before-report.json`, `before-report.xml`
  - After: `security-reports/checkov/after-report.txt`, `after-report.json`, `after-report.xml`

---

## 1. Scan Summary (Before vs. After)

| Metric | Before Remediation | After Remediation |
|---|---:|---:|
| **Passed Checks** | 122 | 128 |
| **Failed Checks** | 6 | 0 |
| **Skipped Checks** | 0 | 0 |
| **Total Checks** | 128 | 128 |
| **Pass Rate** | 95.31% | **100%** |

---

## 2. Per-File Breakdown

| Terraform File | Before (Failed / Passed) | After (Failed / Passed) | Failed Check IDs (Before) |
|---|---:|---:|---|
| `monitoring.tf` | **3** / 1 | **0** / 4 | `CKV_AWS_338`, `CKV_AWS_158`, `CKV_AWS_26` |
| `compute.tf` | **1** / 6 | **0** / 7 | `CKV_AWS_79` |
| `security.tf` | **1** / 6 | **0** / 7 | `CKV_AWS_24` |
| `storage.tf` | **1** / 64 | **0** / 65 | `CKV_AWS_56` |
| `iam.tf` | 0 / 14 | 0 / 14 | — |
| `network.tf` | 0 / 29 | 0 / 29 | — |
| `main.tf` | 0 / 2 | 0 / 2 | — |
| `outputs.tf` | 0 / 0 | 0 / 0 | — |
| `variables.tf` | 0 / 0 | 0 / 0 | — |
| `terraform.tfvars.example` | 0 / 0 | 0 / 0 | — |

---

## 3. Deep Dive: `monitoring.tf` (3 of 6 Failures)

`monitoring.tf` defines the application CloudWatch Log Group (`aws_cloudwatch_log_group.ems_app`) and the security alert SNS topic (`aws_sns_topic.ems_alerts`).

### Before Remediation (`before-report.txt`)

```hcl
resource "aws_cloudwatch_log_group" "ems_app" {
  name              = "/aws/ems/application"
  retention_in_days = 7
  tags              = { Name = "ems-application-logs" }
}

resource "aws_sns_topic" "ems_alerts" {
  name = "ems-security-alerts"
  tags = { Name = "ems-security-alerts" }
}
```

**Failed Checks in `monitoring.tf`:**

1. **`CKV_AWS_338` — Ensure CloudWatch log groups retains logs for at least 1 year**
   - **Resource:** `aws_cloudwatch_log_group.ems_app`
   - **Issue:** `retention_in_days = 7` deletes logs after 7 days.
   - **Risk:** Insufficient retention impairs forensic investigation, incident response, and compliance auditing.

2. **`CKV_AWS_158` — Ensure that CloudWatch Log Group is encrypted by KMS**
   - **Resource:** `aws_cloudwatch_log_group.ems_app`
   - **Issue:** Missing `kms_key_id`.
   - **Risk:** Application logs lack customer-managed KMS encryption (CMK) control and key rotation governance.

3. **`CKV_AWS_26` — Ensure all data stored in the SNS topic is encrypted**
   - **Resource:** `aws_sns_topic.ems_alerts`
   - **Issue:** Missing `kms_master_key_id`.
   - **Risk:** Security alert payloads published to SNS are not encrypted at rest using a customer-managed KMS key.

### After Remediation (`infrastructure/terraform/monitoring.tf` & `after-report.txt`)

```hcl
resource "aws_cloudwatch_log_group" "ems_app" {
  name              = "/aws/ems/application"
  retention_in_days = 365
  kms_key_id        = aws_kms_key.ems.arn
  tags              = { Name = "ems-application-logs" }
}

resource "aws_sns_topic" "ems_alerts" {
  name              = "ems-security-alerts"
  kms_master_key_id = aws_kms_key.ems.arn
  tags              = { Name = "ems-security-alerts" }
}
```

**Changes Applied:**
- Updated `retention_in_days` from `7` to `365` (1 year) on `aws_cloudwatch_log_group.ems_app` → **`CKV_AWS_338` PASSED**.
- Configured `kms_key_id = aws_kms_key.ems.arn` on `aws_cloudwatch_log_group.ems_app` (referencing the customer-managed KMS key with automatic key rotation enabled in `network.tf`) → **`CKV_AWS_158` PASSED**.
- Configured `kms_master_key_id = aws_kms_key.ems.arn` on `aws_sns_topic.ems_alerts` → **`CKV_AWS_26` PASSED**.

---

## 4. Other Remediated Findings (`compute.tf`, `security.tf`, `storage.tf`)

| File | Check ID | Resource | Before (Vulnerable) | After (Remediated) | Security Impact |
|---|---|---|---|---|---|
| `compute.tf` | `CKV_AWS_79` | `aws_instance.ems` | `http_tokens = "optional"` | `http_tokens = "required"` | Enforces IMDSv2 session tokens, protecting EC2 metadata credentials against SSRF |
| `security.tf` | `CKV_AWS_24` | `aws_security_group.ems_web` | Ingress TCP port `22` (SSH) from `0.0.0.0/0` | Public SSH ingress rule removed | Eliminates internet-exposed SSH attack surface |
| `storage.tf` | `CKV_AWS_56` | `aws_s3_bucket_public_access_block.ems` | `restrict_public_buckets = false` | `restrict_public_buckets = true` | Enforces full S3 Block Public Access controls on `ems_documents` |

---

## 5. Checkov Commands Used for Terraform

Scan the Terraform directory directly:

```powershell
checkov -d infrastructure/terraform --framework terraform
```

Generate CLI, JSON, and JUnit XML reports:

```powershell
checkov -d infrastructure/terraform --framework terraform -o cli -o json -o junitxml --output-file-path security-reports/checkov
```

Using Docker:

```powershell
docker run --rm -v "${PWD}/infrastructure/terraform:/tf" bridgecrew/checkov -d /tf --framework terraform
```

---

## 6. Key Takeaway (Checkov + Prowler)

- **Checkov** provides **static (shift-left) IaC verification** before deployment, bringing Terraform findings from **6 failed checks down to 0 (128/128 passed)**.
- As documented in `security-reports/prowler/drift/drift-assessment.md`, **Prowler** complements Checkov by assessing the **live AWS environment** to detect configuration drift and runtime gaps that static code analysis alone cannot observe.
