# Example 9 — EC2 and Security Group Assessment

## Objective
Identify and remediate insecure AWS security group configurations using Prowler.

## Initial Assessment
- Total findings: 9
- Passed: 5
- Failed: 4
- Pass rate: 55.56%
- Lab security group inbound rules: 1

## Remediation
Removed the public SSH inbound rule allowing TCP port 22 from 0.0.0.0/0 in the isolated lab security group.

The security group remained unattached to any EC2 instance.

## Final Assessment
- Total findings: 9
- Passed: 5
- Failed: 4
- Pass rate: 55.56%
- Lab security group inbound rules: 0
- Inbound rule reduction: 100%

## Assessment Limitations
Prowler did not report the public SSH rule as an individual failed finding for the unattached security group. Consequently, the overall pass rate remained unchanged despite the verified configuration improvement.

## Residual Risks
Three Network ACL findings and one unused security group finding remain pending.

## Conclusion
The security group configuration was successfully hardened by removing its public SSH rule. This exercise demonstrated that security improvements should be evaluated using actual resource configurations alongside automated assessment scores.