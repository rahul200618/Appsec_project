# A5 — Cloud Security Posture Assessment and Remediation

**Cybersecurity Sprint 2**  
**Atria University**  
**Project:** Employee Management System (EMS)  
**Assessment date:** December 15, 2026

## 1. Executive Summary

The objective of this assessment was to identify AWS cloud security misconfigurations, implement authorized remediation, evaluate compliance and understand configuration drift.

Prowler was used to assess actual AWS resources, while Checkov evaluated Terraform infrastructure source code.

The final assessment demonstrated a reduction of eight failed findings and an improvement in the automated finding pass rate from 45.92% to 56.31%.

## 2. Assessment Environment

- Cloud provider: Amazon Web Services
- Region: Asia Pacific (Hyderabad), ap-south-2
- Scanner: Prowler v5.56.0
- Authentication: IAM Identity Center with temporary credentials
- Permission set: ProwlerAudit
- Managed policies: SecurityAudit and ViewOnlyAccess
- Execution environment: Docker
- Infrastructure security scanner: Checkov v3.4.14

## 3. Assessment Scope

The combined Prowler assessment included IAM, EC2, VPC, S3, CloudTrail and CloudWatch.

A separate assessment was conducted using the CIS AWS Foundations Benchmark v6.0.

## 4. Baseline and Final Assessment

| Metric | Baseline | Final |
|---|---:|---:|
| Automated findings | 98 | 103 |
| Passed | 45 | 58 |
| Failed | 53 | 45 |
| Resources assessed | 42 | 43 |
| Manual findings | 1 | 1 |
| Pass rate | 45.92% | 56.31% |

## 5. Security Improvement

- Net reduction in failed findings: 8
- Percentage reduction in failed findings: 15.09%
- Pass rate improvement: 10.39 percentage points

Seven IAM password policy checks and one S3 versioning check transitioned from FAIL to PASS.

The five additional passing findings were associated with an additional IAM test user and were not classified as genuine remediations.

## 6. Service-wise Assessment

| Service | Before PASS | Before FAIL | After PASS | After FAIL |
|---|---:|---:|---:|---:|
| IAM | 31 | 18 | 43 | 11 |
| EC2 | 5 | 4 | 5 | 4 |
| S3 | 8 | 10 | 9 | 9 |
| CloudTrail | 0 | 5 | 0 | 5 |
| CloudWatch | 1 | 15 | 1 | 15 |
| VPC | 0 | 1 | 0 | 1 |
| Total | 45 | 53 | 58 | 45 |

## 7. Remediation Activities

### IAM Security

A stronger account password policy was implemented, including minimum password length, uppercase and lowercase characters, numbers, symbols, password expiration and password reuse prevention.

Seven previously failed IAM password policy findings were resolved.

### EC2 Security

The unrestricted SSH inbound rule was removed from the isolated lab security group.

Inbound rules decreased from one to zero. The automated EC2 pass rate remained unchanged because the security group was unattached.

### S3 Security

Object versioning was enabled on the lab bucket.

The versioning finding changed from FAIL to PASS. Bucket-level public access protection and SSE-S3 encryption remained enabled.

### Logging and Monitoring

The logging assessment identified 21 failed automated findings involving CloudTrail, CloudWatch and VPC configuration.

Additional monitoring infrastructure was not provisioned due to classroom cost restrictions.

## 8. Compliance Assessment

Framework: CIS AWS Foundations Benchmark v6.0

- Automated findings: 61
- Passed: 31
- Failed: 30
- Manual checks: 2
- Automated finding pass rate: 50.82%

The assessment mapped AWS security findings to recognized benchmark controls. The calculated pass rate does not constitute formal compliance certification.

## 9. Configuration Drift Assessment

| Tool | Passed | Failed | Pass rate |
|---|---:|---:|---:|
| Checkov | 128 | 0 | 100% |
| Prowler EC2 | 5 | 4 | 55.56% |

The Terraform infrastructure was assessed statically but was not available as deployed, state-managed resources for a refresh-only plan.

Configuration drift was therefore demonstrated conceptually. No actual Terraform-managed drift is claimed.

## 10. Residual Security Findings

| Severity | Remaining findings |
|---|---:|
| Critical | 1 |
| High | 9 |
| Medium | 26 |
| Low | 9 |
| Total | 45 |

The remaining risks include excessive administrative privileges, root usage, IAM role trust protection gaps, missing account-level S3 public access protection, permissive network ACLs and inadequate logging and monitoring.

Detailed risk assessment and treatment recommendations are documented in the cloud risk register.

## 11. Cost Management

The practical was conducted under classroom cost restrictions. Additional paid workloads and monitoring infrastructure were not provisioned for remediation or configuration drift demonstration.

Actual AWS charges must be verified through the billing dashboard.

## 12. Cleanup

Temporary lab resources are scheduled for removal after assessment evidence is preserved.

Cleanup status, final billing status and credential removal must be recorded after verification.

## 13. Conclusion

The cloud security assessment demonstrated the importance of combining static infrastructure code scanning, live cloud configuration assessment, remediation and compliance mapping.

Eight genuine failed findings were resolved, and the isolated lab security group was hardened. The final assessment reduced failed findings by 15.09%, while identifying residual risks requiring further review.

The exercise demonstrated that secure infrastructure code does not automatically guarantee a securely configured live cloud environment.