# A5 — Cloud Security Risk Register

**Project:** Employee Management System (EMS)  
**Assessment tool:** Prowler v5.56.0  
**Region:** ap-south-2  
**Assessment date:** December 15, 2026

## Risk Assessment Methodology

Risk Score = Likelihood × Impact

- Low: 1–2
- Medium: 3–4
- High: 6–9

## Open Cloud Security Risks

| ID | Security finding | Findings | L | I | Score | Priority |
|---|---|---:|---:|---:|---:|---|
| C01 | Excessive administrative permissions | 1 | 2 | 3 | 6 | High |
| C02 | Recent root account usage | 1 | 2 | 3 | 6 | High |
| C03 | IAM service role trust protection gaps | 5 | 1 | 3 | 3 | Medium |
| C04 | Unused Bedrock permissions in IAM roles | 3 | 1 | 2 | 2 | Low |
| C05 | AWS Support access role missing | 1 | 1 | 2 | 2 | Low |
| C06 | Unrestricted Network ACL ingress, including SSH and RDP | 3 | 1 | 3 | 3 | Medium |
| C07 | Unused lab security group | 1 | 1 | 1 | 1 | Low |
| C08 | Account-level S3 public access protection missing | 1 | 2 | 3 | 6 | High |
| C09 | S3 HTTPS enforcement policy missing | 1 | 1 | 2 | 2 | Low |
| C10 | S3 KMS encryption not enabled | 1 | 1 | 2 | 2 | Low |
| C11 | S3 MFA Delete disabled | 1 | 1 | 2 | 2 | Low |
| C12 | S3 access logging disabled | 1 | 1 | 2 | 2 | Low |
| C13 | S3 cross-region replication missing | 1 | 1 | 1 | 1 | Low |
| C14 | S3 event notifications missing | 1 | 1 | 1 | 1 | Low |
| C15 | S3 lifecycle configuration missing | 1 | 1 | 1 | 1 | Low |
| C16 | S3 Object Lock disabled | 1 | 1 | 1 | 1 | Low |
| C17 | Active CloudTrail trail and management-event trail logging missing | 2 | 2 | 3 | 6 | High |
| C18 | Bedrock API logging missing | 1 | 1 | 2 | 2 | Low |
| C19 | S3 object-level read and write logging missing | 2 | 1 | 2 | 2 | Low |
| C20 | CloudWatch security metric filters and alarms missing | 15 | 2 | 3 | 6 | High |
| C21 | VPC infrastructure limited to one region | 1 | 1 | 2 | 2 | Low |

Total failed findings represented: 45.

## Additional CIS Assessment Risks

| ID | Security finding | L | I | Score | Priority |
|---|---|---:|---:|---:|---|
| C22 | IAM Access Analyzer not enabled | 1 | 3 | 3 | Medium |
| C23 | AWS Config recorder not enabled | 2 | 2 | 4 | Medium |
| C24 | Security Hub not enabled | 2 | 2 | 4 | Medium |

These three findings were identified by the CIS assessment outside the final six-service scan scope.

## Risk Treatment

| Risk IDs | Recommended treatment | Status |
|---|---|---|
| C01–C04 | Review least privilege, root usage and service-role permissions with administrator | Pending review |
| C05 | Review support access requirements | Pending |
| C06 | Review subnet dependencies and restrict unnecessary NACL ingress | Pending |
| C07 | Delete the unattached lab security group | Scheduled cleanup |
| C08 | Review account-wide dependencies and enable public access protection where approved | Pending |
| C09–C16 | Review storage hardening requirements based on data sensitivity and costs | Pending or lab cleanup |
| C17–C20 | Plan centralized activity logging and security monitoring | Deferred pending approval |
| C21 | Evaluate multi-region resilience requirements | Deferred |
| C22–C24 | Evaluate security service requirements and associated costs | Pending approval |

## Successfully Remediated Findings

| Finding | Before | After | Status |
|---|---|---|---|
| IAM password policy | Seven failed checks | Seven passed checks | Resolved |
| Public SSH rule on isolated lab SG | One inbound rule | Zero inbound rules | Resolved |
| S3 object versioning | Disabled | Enabled | Resolved |

## Manual Verification

- Bedrock AgentCore data-event logging could not be automatically assessed.
- Account contact information and security alternate contact require manual verification.

## Assessment Assumptions

Likelihood and impact scores reflect a minimal classroom environment, an empty S3 lab bucket and an unattached lab security group. These ratings must be reassessed before applying them to production infrastructure.

No formal risk acceptance or completed cleanup is claimed without administrator approval and verification.