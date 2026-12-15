# Example 11 — CloudTrail and CloudWatch Security Assessment

## Objective
Assess AWS activity logging, monitoring and network visibility using Prowler.

## Assessment Results
- Prowler version: 5.56.0
- AWS region: ap-south-2
- Automated findings: 22
- Passed: 1
- Failed: 21
- Manual findings: 1
- Resources assessed: 4
- Pass rate: 4.55%

## Service-wise Findings
- CloudTrail: 5 failed checks and 1 manual check.
- CloudWatch: 1 passed and 15 failed checks.
- VPC: 1 failed check.

## Severity Distribution
- Critical: 0
- High: 1
- Medium: 17
- Low: 3

## Security Observations
No active CloudTrail logging trail was detected. CloudWatch security metric filters and alarms were not configured. CloudWatch cross-account sharing was disabled and passed the security assessment.

## Recommended Remediation
- Configure multi-region CloudTrail logging when approved.
- Enable appropriate log validation, encryption and retention.
- Configure CloudWatch alarms for critical security events.
- Evaluate network monitoring and VPC resilience requirements.

## Assessment Limitations
The Bedrock AgentCore logging check required manual assessment because the available permissions did not permit resource enumeration.

Additional monitoring infrastructure was not provisioned during this assessment because of classroom cost restrictions. Identified risks remain pending remediation.

## Conclusion
The assessment identified gaps in cloud logging and security monitoring. CloudTrail Event History can be examined separately to investigate authorized infrastructure changes without provisioning additional trails.