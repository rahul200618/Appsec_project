# Infrastructure as Code Implementation Report

- **Course / Sprint:** Cybersecurity Sprint 2 – Cloud-Native Security & Container Hardening
- **Artefact:** A3 – Infrastructure as Code Using Terraform
- **Institution:** Atria University
- **Student Name:** Rahul A
- **Student ID:** Au24ug046
- **Application Name:** Khata – MERN Expense Management System (EMS)
- **Date:** 2026-12-09

---

## 1. Objective

To define reproducible AWS cloud infrastructure configurations for the containerized MERN EMS application (`version2`) using Terraform (`infrastructure/terraform/`), establishing a statically validated Infrastructure as Code (IaC) baseline for subsequent security assessment with Checkov (Artefact A4).

---

## 2. Tools Used

- **Terraform:** `Terraform v1.17.3` (`windows_amd64`)
- **AWS Provider:** `hashicorp/aws` (`~> 6.0`, locked at `v6.75.0` in `.terraform.lock.hcl`)
- **Reference Region:** `ap-south-1` (AWS Mumbai)
- **Supporting Tools:** Docker Desktop, PowerShell, Git & GitHub

---

## 3. Infrastructure Architecture

```mermaid
flowchart TB
    Users["Internet / Users"] --> IGW["Internet Gateway (ems-igw)"]
    subgraph AWS["AWS Cloud (ap-south-1)"]
        subgraph VPC["EMS VPC (10.0.0.0/16)"]
            IGW --> PublicRT["Public Route Table (0.0.0.0/0 -> IGW)"]
            PublicRT --> PublicSubnet["Public Subnet (10.0.1.0/24, ap-south-1a)"]
            PrivateRT["Private Route Table (local only)"] --> PrivateSubnet["Private Subnet (10.0.2.0/24, ap-south-1a)"]
            subgraph SG["Security Group (ems-web-security-group)"]
                EC2["EC2 (ems-server, t3.micro, 20 GiB gp3 EBS)"]
            end
            PublicSubnet --> SG
        end
        IAM["IAM Role (ems-application-role) + Policy"] -.-> EC2
        S3["Amazon S3 Bucket (ems-documents)"]
        EC2 -. "S3 API requests" .-> S3
    end
```

---

## 4. Infrastructure Components & Configuration Files

All configuration files live under `infrastructure/terraform/`:

- `main.tf`: Requires Terraform `>= 1.6` and `hashicorp/aws ~> 6.0`, configured for region `ap-south-1`.
- `variables.tf`: Declares `ami_id`, `instance_type` (default `t3.micro`), and `bucket_name`.
- `network.tf`: Defines `aws_vpc.ems` (`10.0.0.0/16`), `aws_subnet.public` (`10.0.1.0/24`), `aws_subnet.private` (`10.0.2.0/24`), `aws_internet_gateway.ems`, `aws_route_table.public`, `aws_route_table.private`, and route table associations.
- `security.tf`: Defines `aws_security_group.ems_web` with intentionally permissive ingress (`80`, `22`, `5000`, `27017` on `0.0.0.0/0`) and unrestricted egress for A4 Checkov assessment.
- `compute.tf`: Defines `aws_instance.ems` (`t3.micro`, 20 GiB `gp3` root volume with `encrypted = false`, `http_tokens = "optional"`, `monitoring = false`, `associate_public_ip_address = true`).
- `iam.tf`: Defines `aws_iam_role.ems` for EC2 and `aws_iam_role_policy.ems` with intentionally broad `Action = "*"` / `Resource = "*"` for A4 Checkov assessment.
- `storage.tf`: Defines `aws_s3_bucket.ems_documents` and `aws_s3_bucket_public_access_block.ems` with public access block flags intentionally set to `false` for A4 Checkov assessment.
- `outputs.tf`: Exports `vpc_id`, `public_subnet_id`, `private_subnet_id`, `instance_id`, `security_group_id`, and `storage_bucket`.
- `terraform.tfvars.example`: Provides non-deployable placeholder inputs (`REPLACE_WITH_VALID_AMI_ID`, `t3.micro`, `replace-with-unique-bucket-name`).
- `.gitignore`: Excludes `.terraform/`, `*.tfstate*`, `*.tfplan`, `tfplan`, `*.tfvars`, `*.tfvars.json`, and `crash.log`.

---

## 5. Configuration Validation

Executed from the repository root:

- `terraform -chdir=infrastructure/terraform init -backend=false` → Initialized `hashicorp/aws v6.75.0` and generated `.terraform.lock.hcl`.
- `terraform -chdir=infrastructure/terraform fmt -recursive` → Formatted all `.tf` files.
- `terraform -chdir=infrastructure/terraform validate -json` → `"valid": true`, `"error_count": 0`, `"warning_count": 0`.

Validation evidence artefacts saved in `security-reports/terraform/`:
- `version.txt`
- `validation.json`
- `providers.txt`

---

## 6. Infrastructure Inventory

| Resource | Quantity |
| --- | ---: |
| VPC (`aws_vpc`) | 1 |
| Subnets (`aws_subnet`) | 2 |
| Internet Gateway (`aws_internet_gateway`) | 1 |
| Route tables (`aws_route_table`) | 2 |
| Route table associations (`aws_route_table_association`) | 2 |
| Security group (`aws_security_group`) | 1 |
| EC2 instance (`aws_instance`) | 1 |
| IAM role (`aws_iam_role`) | 1 |
| IAM policy (`aws_iam_role_policy`) | 1 |
| S3 bucket (`aws_s3_bucket`) | 1 |
| S3 public access configuration (`aws_s3_bucket_public_access_block`) | 1 |
| **Total defined resources** | **14** |

*(These resources are defined and validated in code only; none have been provisioned on AWS.)*

---

## 7. Preliminary Security Observations (Baseline for A4 Checkov)

| ID | Potential Security Finding | Component | Current Baseline Setting |
| --- | --- | --- | --- |
| **I01** | Unrestricted SSH access | Security group (`security.tf`) | Port `22` open to `0.0.0.0/0` |
| **I02** | Unrestricted backend port | Security group (`security.tf`) | Port `5000` open to `0.0.0.0/0` |
| **I03** | Unrestricted MongoDB port | Security group (`security.tf`) | Port `27017` open to `0.0.0.0/0` |
| **I04** | Unrestricted outbound traffic | Security group (`security.tf`) | Egress `-1` (`0.0.0.0/0`) |
| **I05** | Disk encryption not explicitly enabled | EC2 (`compute.tf`) | `root_block_device.encrypted = false` |
| **I06** | IMDSv1 permitted | EC2 (`compute.tf`) | `metadata_options.http_tokens = "optional"` |
| **I07** | Detailed monitoring disabled | EC2 (`compute.tf`) | `monitoring = false` |
| **I08** | Excessive IAM permissions | IAM (`iam.tf`) | `Action = "*"`, `Resource = "*"` |
| **I09** | S3 public access protections disabled | S3 (`storage.tf`) | All 4 `aws_s3_bucket_public_access_block` flags `false` |
| **I10** | S3 versioning not configured | S3 (`storage.tf`) | No `aws_s3_bucket_versioning` resource |
| **I11** | S3 access logging not configured | S3 (`storage.tf`) | No `aws_s3_bucket_logging` resource |
| **I12** | VPC flow logs not configured | VPC (`network.tf`) | No `aws_flow_log` resource |

---

## 8. Version Control Evidence

- **Git Commit ID:** *Record after committing `infrastructure/terraform` and `security-reports/terraform`*
- **Baseline Tag:** `sprint2-iac-baseline-v1` (recommended after review & commit)

---

## 9. Limitations

- The AWS infrastructure has been defined and statically validated (`terraform validate`) without AWS credentials and has **not** been provisioned (`terraform apply` was intentionally not executed).
- Runtime security, actual network reachability, and live cloud security posture have not been assessed.

---

## 10. Conclusion

The 14-resource Terraform configuration under `infrastructure/terraform/` provides a clean, validated, reproducible AWS baseline for the MERN EMS application, intentionally preserving baseline misconfigurations (`I01`–`I12`) for static IaC security scanning and remediation in **Artefact A4 (Checkov)**.
