# Sprint 2 — Complete Presentation Brief (For PPT Generation)

## 1. Student & Project Metadata
- **Student Name:** Rahul A
- **USN / Student ID:** Au24ug046
- **Institution:** Atria University
- **Course / Sprint:** Cybersecurity Sprint 2 – Cloud-Native Security & Container Hardening
- **Project Name:** Khata — MERN Expense Management System (EMS) (`version2`)
- **GitHub Repository:** `https://github.com/rahul200618/Appsec_project.git`

---

## 2. End-to-End Sprint 2 Architecture & Storyline

Use this flow across slides to show defense-in-depth from container build → IaC → live cloud → runtime hardening → CI/CD:

1. **A1 (Dockerization):** Containerize React frontend + Express backend + MongoDB with Nginx reverse proxy.
2. **A2 (Trivy):** Scan images, `package-lock.json`, secrets, and Dockerfiles; eliminate all CVEs and misconfigurations.
3. **A3 (Terraform):** Define reproducible 14-resource AWS infrastructure baseline in HCL (`infrastructure/terraform/`).
4. **A4 (Checkov — Focus: `monitoring.tf`):** Scan Terraform statically, fix 6 baseline failures (3 in `monitoring.tf`), reach `128/128` (`100%`).
5. **A5 (Prowler — Focus: `CloudTrail` & Logging):** Audit live AWS account (`ap-south-2`), apply 8 authorized remediations (`53 → 45` fails), analyze CIS v6.0 compliance, drift vs. Checkov, and document CloudTrail/CloudWatch risks.
6. **A6 (Docker & Kubernetes Hardening):** Harden Docker Compose (runtime secrets, internal network, `pids_limit`, `noexec` `tmpfs`) and deploy hardened MERN Pods to Kubernetes (`ems-lab` with `SecurityContext`, RBAC, NetworkPolicy, `restricted` Pod Security Admission).
7. **A7 (Remediation & Automated Security Pipeline):** Consolidate remediations and automate scanning via GitHub Actions.

---

## 3. Artefact-by-Artefact Verified Data & Visual Suggestions

### A1 — MERN Application Dockerization
- **Files:** `version2/backend/Dockerfile`, `version2/frontend/Dockerfile`, `version2/frontend/nginx.conf`, `docker-compose.yml`
- **Architecture:**
  - Browser (`127.0.0.1:8080`) → `khata-frontend` (`nginxinc/nginx-unprivileged:alpine`, port `8080`, proxies `/api/*` → `http://backend:5000`) → `khata-backend` (`node:22-alpine`, internal port `5000` only) → MongoDB.
- **Suggested Visual:** 3-tier architecture diagram showing localhost-only `8080` exposure and unpublished internal `5000` / `27017` ports, plus placeholder for screenshot of `docker compose ps` + working web app.

### A2 — Trivy Container Vulnerability Assessment
- **Scanner:** Aqua Trivy `0.77.0` (verified `2026-12-11`)
- **Hardening Changes:** Multi-stage builds, `apk upgrade --no-cache`, stripped `npm`/`npx`/`corepack` from runtime backend, switched frontend from root `nginx:alpine` to `nginxinc/nginx-unprivileged:alpine` (`USER 101`), upgraded `mongoose` (`^9.13.4`), `minimatch` (`^11.0.10`), `react-router-dom` (`^7.18.7`), `vite` (`^7.3.8`), `tailwindcss` (`^4.3.5`).
- **Before vs. After Metrics:**
  - `ems-backend:v1`: **49** (`1` Critical, `32` High, `15` Medium, `1` Low) → **0**
  - `ems-frontend:v1`: **33** (`13` High, `11` Medium, `9` Low) → **0**
  - Filesystem (`package-lock.json`): **14** (`2` High, `10` Medium, `2` Low) → **0**
  - Secrets: **0** → **0**
  - Misconfigurations (`trivy config`): **3 FAIL** (`1` High `DS-0002`, `2` Low `DS-0026`) → **0 FAIL**
- **Suggested Visual:** Grouped bar chart comparing Before (`49`, `33`, `14`, `3`) vs. After (`0`, `0`, `0`, `0`).

### A3 — Terraform Infrastructure as Code
- **Tooling:** Terraform `v1.17.3`, `hashicorp/aws` (`~> 6.0`, locked `v6.75.0`), reference region `ap-south-1`
- **Files (`infrastructure/terraform/`):** `main.tf`, `variables.tf`, `network.tf`, `security.tf`, `compute.tf`, `iam.tf`, `storage.tf`, `monitoring.tf`, `outputs.tf`, `terraform.tfvars.example`
- **Baseline Inventory:** 14 resources across VPC, 2 subnets (public/private), IGW, 2 route tables, SG, EC2 (`t3.micro`), IAM role/policy, S3 bucket + public access block (`terraform validate`: `"valid": true, "error_count": 0`).
- **Note:** Statically validated in code only (`terraform apply` intentionally not executed to avoid cloud spend).
- **Suggested Visual:** AWS VPC architecture diagram (`ap-south-1`) + placeholder for `terraform init/validate` screenshot.

### A4 — Checkov Infrastructure Security Assessment (**Primary Focus: `monitoring.tf`**)
- **Scanner:** Checkov `v3.4.14` (`checkov -d infrastructure/terraform --framework terraform`)
- **Overall Before vs. After:**
  - **Before:** `122` Passed, **`6` Failed**, `0` Skipped (`95.31%` pass rate)
  - **After:** **`128` Passed**, **`0` Failed**, `0` Skipped (**`100%` pass rate**)
- **Per-File Failure Breakdown (Before → After):**
  - **`monitoring.tf`:** **3 → 0** (`CKV_AWS_338`, `CKV_AWS_158`, `CKV_AWS_26`)
  - `compute.tf`: **1 → 0** (`CKV_AWS_79` — enforced IMDSv2 `http_tokens = "required"`)
  - `security.tf`: **1 → 0** (`CKV_AWS_24` — removed port `22` `0.0.0.0/0` SSH ingress)
  - `storage.tf`: **1 → 0** (`CKV_AWS_56` — set `restrict_public_buckets = true`)
  - `iam.tf` (`14` passed), `network.tf` (`29` passed), `main.tf` (`2` passed): `0` failures
- **Deep Dive on `monitoring.tf` (Half of All Baseline Checkov Failures):**
  - **Resources:** `aws_cloudwatch_log_group.ems_app` (`/aws/ems/application`) and `aws_sns_topic.ems_alerts` (`ems-security-alerts`).
  - **3 Failed Checks Fixed:**
    1. `CKV_AWS_338` (*CloudWatch log group retains logs ≥ 1 year*): `retention_in_days` increased from `7` → **`365`**.
    2. `CKV_AWS_158` (*CloudWatch log group encrypted by KMS*): added `kms_key_id = aws_kms_key.ems.arn`.
    3. `CKV_AWS_26` (*SNS topic encrypted at rest*): added `kms_master_key_id = aws_kms_key.ems.arn`.
  - **Related KMS & Logging Resources (`network.tf`):**
    - `aws_kms_key.ems`: Customer-managed key (`enable_key_rotation = true`, `deletion_window_in_days = 7`) with a least-privilege key policy granting `logs.<region>.amazonaws.com` scoped via `kms:EncryptionContext:aws:logs:arn` + IAM root administration.
    - `aws_cloudwatch_log_group.vpc_flow_logs` (`/aws/vpc/ems-flow-logs`, `365` days, KMS encrypted) + `aws_flow_log.ems` (`ALL` traffic) + `aws_iam_role.vpc_flow_logs`.
- **Suggested Visual:** Side-by-side HCL code diff of `monitoring.tf` (Before vs. After) + KMS key dependency diagram (`aws_kms_key.ems` → `ems_app` log group & `ems_alerts` SNS topic & `vpc_flow_logs`) + donut/bar chart of `122/128` → `128/128`.

### A5 — Prowler Cloud Security Posture Assessment (**Primary Focus: `CloudTrail` & Related Logging Resources**)
- **Scanner & Scope:** Prowler `v5.56.0`, AWS Region `ap-south-2`, IAM Identity Center `ProwlerAudit` role (`SecurityAudit` + `ViewOnlyAccess`), services: `IAM, EC2, VPC, S3, CloudTrail, CloudWatch`, Date: `2026-12-15`.
- **Overall Before vs. After:**
  - Automated findings: `98` → `103` (+5 from `TEST` IAM user)
  - Passed: `45` → `58` (+8 genuine remediations, +5 `TEST` user)
  - **Failed:** **`53` → `45`** (`-8` / `-15.09%` reduction)
  - Automated Pass Rate: **`45.92%` → `56.31%`** (`+10.39` percentage points)
  - Remaining 45 FAIL by severity: **1 Critical, 9 High, 26 Medium, 9 Low**
  - Remaining 45 FAIL by service: `CloudWatch (15)`, `IAM (11)`, `S3 (9)`, `CloudTrail (5)`, `EC2 (4)`, `VPC (1)`
- **Verified Remediations (8 checks):**
  - `7` IAM account password policy checks (`min length 14`, uppercase, lowercase, number, symbol, 90-day expiry, reuse 24).
  - `1` S3 object versioning check (`s3_bucket_object_versioning`).
  - *(Also removed public SSH rule from isolated lab EC2 SG, though EC2 automated fail count stayed 4 because SG remained unattached.)*
- **Deep Dive on CloudTrail & Related Logging/Monitoring Resources (`logging-assessment.md`):**
  - Focused Logging Scan (`CloudTrail`, `CloudWatch`, `VPC`): `22` automated checks → `1` Passed, **`21` Failed** (`4.55%` pass rate) + `1` Manual (`4` resources assessed: `1` High, `17` Medium, `3` Low).
  - **CloudTrail (`5` Failed + `1` Manual):**
    1. `cloudtrail_multi_region_enabled` (**High**) — No CloudTrail trails enabled with logging were found (`C17`).
    2. `cloudtrail_multi_region_enabled_logging_management_events` (**Low**) — No trails logging read/write management events (`C17`).
    3. `cloudtrail_bedrock_logging_enabled` (**Medium**) — No trails configured to log Amazon Bedrock API calls (`C18`).
    4. `cloudtrail_s3_dataevents_read_enabled` (**Low**) — No data events recording S3 object-level read operations (`C19`).
    5. `cloudtrail_s3_dataevents_write_enabled` (**Low**) — No data events recording S3 object-level write operations (`C19`).
    6. `cloudtrail_agentcore_data_events_enabled` (**Manual**, Medium) — `bedrock-agentcore:List*` permissions unavailable.
  - **Related CloudWatch (`15` Failed, `1` Passed) & VPC (`1` Failed) Resources:**
    - `15` failed CloudWatch Logs metric filters & alarms (`C20`, High risk score `6`): missing alerts for unauthorized API calls, root usage, IAM/SG/NACL/VPC/CloudTrail configuration changes, console sign-in failures, KMS key deletion/disabling, and S3 policy changes. (`1` Passed: CloudWatch cross-account sharing disabled.)
    - `1` failed VPC finding (`C21`: single-region VPC).
    - **CIS AWS Foundations Benchmark v6.0 (`compliance-assessment.md`):** `61` automated (`31` PASS, `30` FAIL, `50.82%`), including `0/3` CloudTrail and `0/15` CloudWatch.
  - **Why CloudTrail/CloudWatch Remained Open & Recommended Architecture:**
    - Deferred due to classroom cost restrictions (`final-assessment.md`, `logging-assessment.md`).
    - Recommended target pipeline: **Multi-region CloudTrail** (management + S3 data events, log file validation, SSE-KMS) → **S3 Log Archive Bucket** (versioned, encrypted, public-access blocked) + **CloudWatch Log Group** → **15 Metric Filters & SNS Security Alarms**.
    - Zero-cost interim control: **CloudTrail Event History** (90-day management event lookup without extra trail cost).
- **Static vs. Runtime Drift Insight (`drift-assessment.md`):**
  - Checkov (`128/128`, `100%`) proves Terraform *code* is secure, while Prowler (`45` failed on live AWS) proves static IaC scans cannot replace continuous live CSPM because Terraform wasn't deployed and live accounts accumulate drift/admin-level gaps.
- **Suggested Visuals:**
  1. Service-wise Before vs. After stacked bar chart (`IAM 18→11`, `S3 10→9`, `CloudWatch 15→15`, `CloudTrail 5→5`, `EC2 4→4`, `VPC 1→1`).
  2. CloudTrail → S3 / CloudWatch Logs → Metric Filters → SNS Alarms target remediation diagram.
  3. Checkov (`100%` static) vs. Prowler (`56.31%` live) comparison callout.

### A6 — Docker & Kubernetes Hardening
- **Part 1: Docker Hardening (`docker-hardening-report.md`):**
  - Migrated `JWT_SECRET` & `MONGO_URI` from `.env` (which leaked in `before/backend-inspect.json` `.Config.Env`) to Docker Compose file-based `secrets:` (`/run/secrets/*` via `version2/backend/config/secrets.js`, `JWT_ENV=false`, `MONGO_ENV=false`).
  - Segmented networks: `frontend-net` (`Internal=false`) and `database-net` (`Internal=true`), isolating `mongo:7` (`khata-mongo`).
  - Runtime hardening: `read_only: true`, `cap_drop: [ALL]` (`CapEff=0`), `no-new-privileges:true` (`NoNewPrivs=1`), `pids_limit: 100`, `tmpfs` with `rw,noexec,nosuid`, `mem_limit`/`cpus` quotas.
- **Part 2: Kubernetes Hardening (`k8s/`, `kubernetes-hardening-report.md`):**
  - Cluster: Docker Desktop Kubernetes `v1.36.1`, namespace `ems-lab` with `pod-security.kubernetes.io/enforce=restricted`.
  - Manifests: `k8s/backend.yaml`, `k8s/frontend.yaml`, `k8s/rbac.yaml`, `k8s/network-policy.yaml`, plus `ems-secrets`.
  - Hardened controls: `runAsNonRoot: true` (`1000` backend, `101` frontend), `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true`, `capabilities.drop: [ALL]`, `seccompProfile: RuntimeDefault`, `automountServiceAccountToken: false` (also resolved Alpine `/var/run -> /run/secrets` mount collision), CPU/memory `requests` & `limits`, RBAC (`student-viewer` / `pod-reader` can `get` pods = `yes`, `delete` pods = `no`), NetworkPolicy `restrict-backend` (noting honestly that Docker Desktop's default CNI did not enforce dataplane blocking without Calico/Cilium).
  - Verified `/api/health` returned `{"status":"ok","service":"mern-ems","database":"Connected"}`.
- **Suggested Visuals:**
  1. Docker segmented network diagram (`frontend-net` vs `database-net internal: true` + `/run/secrets`).
  2. Kubernetes Pod security architecture diagram (`ems-lab` restricted PSS, `ems-frontend` → `ems-backend:5000` → MongoDB Atlas, RBAC `student-viewer`, `NetworkPolicy`).

### A7 — Remediation & Automated Security Pipeline (Current Status)
- **Existing Automation:** `.github/workflows/security.yml` (Semgrep SAST + custom `semgrep-rules/`, TruffleHog Secret Detection, OWASP ZAP DAST + Final Security Gate), `backend-test.yml`, `mern-dast.yml`, and `version2/docs/REMEDIATION_V2.md`.
- **Pending for Sprint 2 A7 Submission (flag clearly when building slides):**
  - Sprint 2 GitHub Actions workflow YAML automating **Trivy** + **Checkov** (and consolidated Sprint 2 remediation summary).
  - Screenshots to capture before final submission: A1 (running containers + app), A3 (`terraform validate`), A6 (`kubectl get pods -n ems-lab` + app), A7 (green GitHub Actions run).
