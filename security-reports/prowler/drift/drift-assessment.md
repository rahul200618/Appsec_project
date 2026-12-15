# Example 13 — Configuration Drift Assessment

## Objective
Understand configuration drift and the complementary roles of Checkov, Terraform and Prowler.

## Checkov Assessment
- Version: 3.4.14
- Passed checks: 128
- Failed checks: 0
- Skipped checks: 0
- Pass rate: 100%

## Prowler Assessment
- Version: 5.56.0
- Region: ap-south-2
- Total findings: 9
- Passed: 5
- Failed: 4
- Pass rate: 55.56%

## Tool Comparison

| Tool | Purpose | Result |
|---|---|---|
| Checkov | Static infrastructure code security | 128 checks passed |
| Terraform | Managed infrastructure drift detection | Conceptual demonstration |
| Prowler | Live cloud security assessment | 4 failed findings |

## Configuration Drift Demonstration
Configuration drift occurs when actual cloud infrastructure differs from its intended or recorded configuration.

For example, a Terraform security group configuration may restrict SSH access while an administrator manually changes the corresponding cloud resource to permit unrestricted access.

Checkov evaluates the source configuration, Terraform compares managed resources against their recorded state or desired configuration, and Prowler evaluates actual cloud security configurations.

## Assessment Limitations
The Terraform infrastructure was not available as deployed, state-managed resources for this practical. Therefore, the refresh-only plan was not performed, and configuration drift was demonstrated conceptually.

No actual Terraform-managed drift is claimed.

## Conclusion
Although all 128 Checkov checks passed, Prowler identified four remaining cloud security findings. This demonstrates that static infrastructure security checks cannot replace continuous cloud security posture assessments.

No additional AWS infrastructure was provisioned.