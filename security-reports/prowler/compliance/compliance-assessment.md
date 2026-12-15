# Example 12 — CIS Compliance Assessment Using Prowler

## Objective
Assess AWS cloud security configurations against the CIS AWS Foundations Benchmark v6.0 and map findings to recognized security requirements.

## Assessment Configuration
- Scanner: Prowler v5.56.0
- Framework: cis_6.0_aws
- AWS region: ap-south-2
- Authentication: IAM Identity Center ProwlerAudit role
- Assessment date: December 15, 2026

## Assessment Results
- Automated findings: 61
- Passed: 31
- Failed: 30
- Manual checks: 2
- Resources assessed: 33
- Automated finding pass rate: 50.82%

## Severity Distribution
- Critical: 1
- High: 5
- Medium: 20
- Low: 4

## Service-wise Findings

| Service | Passed | Failed | Manual |
|---|---:|---:|---:|
| IAM | 30 | 3 | 0 |
| S3 | 1 | 3 | 0 |
| CloudTrail | 0 | 3 | 0 |
| CloudWatch | 0 | 15 | 0 |
| EC2 | 0 | 3 | 0 |
| AWS Config | 0 | 1 | 0 |
| Access Analyzer | 0 | 1 | 0 |
| Security Hub | 0 | 1 | 0 |
| Account | 0 | 0 | 2 |

## Compliance Mapping

| Control | Security requirement | Evidence | Status |
|---|---|---|---|
| 2.3 | No root access keys | CIS report | PASS |
| 2.4 | Root MFA enabled | CIS report | PASS |
| 2.7 | Strong password length | CIS report | PASS |
| 2.8 | Password reuse prevention | CIS report | PASS |
| 2.15 | Administrative privileges restricted | CIS report | Mixed findings |
| 3.1.4 | S3 public access protection | CIS report | Mixed findings |
| 4.1 | Cloud activity logging | CIS report | FAIL |
| 5.1–5.15 | Security monitoring | CIS report | FAIL |
| 6.2 | Restricted network access | CIS report | FAIL |
| — | Lab security group public SSH restriction | EC2 after-report | Verified |
| — | VPC Flow Logs | AWS configuration | Pending verification |

## Recommended Remediation
Prioritize administrative permission reviews, account-level S3 public access protection, activity logging, network access restrictions and security monitoring.

## Assessment Limitations
Two account-related controls require manual verification. The assessment is restricted to the selected AWS region and available permissions. Additional paid infrastructure was not provisioned due to classroom cost restrictions.

## Conclusion
The CIS v6.0 assessment identified 31 passing and 30 failing automated findings. Previously implemented IAM security improvements were reflected in the assessment. Remaining findings will be documented in the cloud risk register.

The automated finding pass rate of 50.82% does not represent formal CIS compliance certification.