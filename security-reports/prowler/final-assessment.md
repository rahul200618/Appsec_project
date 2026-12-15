# Example 14 — Final Cloud Security Reassessment

## Objective
Verify AWS cloud security improvements by comparing the original baseline assessment with the final assessment after remediation.

## Assessment Configuration
- Scanner: Prowler v5.56.0
- Region: ap-south-2
- Services: IAM, EC2, VPC, S3, CloudTrail and CloudWatch
- Authentication: IAM Identity Center ProwlerAudit role
- Assessment date: December 15, 2026

## Before-and-After Results

| Metric | Before | After |
|---|---:|---:|
| Automated findings | 98 | 103 |
| Passed | 45 | 58 |
| Failed | 53 | 45 |
| Resources assessed | 42 | 43 |
| Manual findings | 1 | 1 |
| Pass rate | 45.92% | 56.31% |

## Security Improvement
- Net reduction in failed findings: 8
- Failed finding reduction: 15.09%
- Pass rate improvement: 10.39 percentage points

## Verified Remediations
Seven IAM password policy findings were resolved by implementing minimum password length, uppercase, lowercase, numeric and symbol requirements, password expiration and password reuse prevention.

S3 object versioning was successfully enabled, resolving one additional failed finding.

The public SSH rule was removed from the isolated EC2 lab security group, reducing inbound rules from one to zero.

## Remaining Findings

| Severity | Count |
|---|---:|
| Critical | 1 |
| High | 9 |
| Medium | 26 |
| Low | 9 |
| Total | 45 |

## Assessment Limitations
The addition of the TEST IAM user introduced five new passing findings. These were distinguished from the eight genuine remediations by comparing individual check IDs and resource IDs.

The EC2 security group remediation did not change the automated finding status because the security group remained unattached.

Manual findings were excluded from pass rate calculations. Monitoring-related risks remain pending due to classroom cost restrictions.

## Conclusion
The final assessment demonstrated measurable improvement in AWS security posture, reducing failed findings from 53 to 45. The automated finding pass rate increased from 45.92% to 56.31%.

Remaining risks will be documented and prioritized during Example 15.