# Lab04 — Troubleshooting

## Overview

After successfully deploying and verifying the infrastructure, I intentionally introduced configuration issues to understand how IAM permissions, VPC routing, security groups and DNS affect private AWS service connectivity.

I followed the troubleshooting process below:

1. Verify the working configuration.
2. Introduce one configuration issue at a time.
3. Observe the affected services.
4. Identify the root cause.
5. Restore the original configuration.
6. Verify that the services work again.

## Troubleshooting Summary

| Test | Configuration Issue | Impact |
|---|---|---|
| TS01 | Remove S3 PutObject permission | S3 upload failure |
| TS02 | Remove S3 GetObject permission | S3 download failure |
| TS03 | Remove Workload VPC peering route | Workload EC2 connectivity failure |
| TS04 | Remove endpoint SG inbound rule | Workload EC2 connectivity failure |
| TS07 | Remove S3 PHZ association | Workload EC2 S3 access failure |
| TS08 | Enable SSM endpoint private DNS | DNS domain conflict |
| TS09 | Disable Workload VPC DNS support | DNS resolution and service connectivity failure |

## TS01 — Remove S3 PutObject Permission

### Configuration Change

Removed `s3:PutObject` from the custom S3 IAM policy attached to both EC2 IAM roles.

### Expected Result

- S3 upload should fail.
- S3 download and listing should continue working.

### Actual Result

Both EC2 instances received an AccessDenied error when attempting to upload objects to S3.

S3 download and listing remained functional.

### Screenshot Evidence

**Shared EC2**

![TS01 Shared EC2](screenshots/ts01-iam-test-ec2-01.PNG)

**Workload EC2**

![TS01 Workload EC2](screenshots/ts01-iam-test-ec2-02.PNG)

### Root Cause

The IAM policy did not allow the `s3:PutObject` action.

Network connectivity and DNS resolution were not affected.

### Restoration

Restored the `s3:PutObject` permission and verified successful uploads from both EC2 instances.

### What I Learned

Successful network connectivity does not guarantee permission to perform AWS service operations. IAM permissions control which actions an EC2 instance can perform.

---

## TS02 — Remove S3 GetObject Permission

### Configuration Change

Removed `s3:GetObject` from the custom S3 IAM policy.

### Expected Result

- S3 download should fail.
- S3 upload and listing should continue working.

### Actual Result

Both EC2 instances received a 403 Forbidden error during the download operation.

S3 uploads remained successful.

### Screenshot Evidence

**IAM policy without GetObject permission**

![TS02 IAM Policy](screenshots/ts02-iam-policy-without-getobject.PNG)

**Shared EC2**

![TS02 Shared EC2](screenshots/ts02-iam-test-ec2-01.PNG)

**Workload EC2**

![TS02 Workload EC2](screenshots/ts02-iam-test-ec2-02.PNG)

**S3 Console**

![TS02 S3 Console](screenshots/ts02-s3-console.PNG)

### Root Cause

The IAM policy did not allow the `s3:GetObject` action required to retrieve S3 objects.

### Restoration

Restored the `s3:GetObject` permission and verified successful downloads from both EC2 instances.

### What I Learned

S3 upload, download and listing operations require different IAM permissions. Removing one permission does not necessarily affect other operations.

---

## TS03 — Remove Workload VPC Peering Route

### Configuration Change

Removed the following route from the Workload VPC route table:

| Destination | Target |
|---|---|
| 10.40.0.0/16 | VPC Peering |

### Expected Result

- Workload EC2 should lose connectivity to the centralized interface endpoints.
- Shared EC2 should remain unaffected.

### Actual Result

The VPC peering connection remained active, but the Workload EC2 could not establish a new Session Manager connection.

The Shared EC2 continued accessing AWS services successfully.

### Screenshot Evidence

**Workload route removed**

![TS03 Route Table](screenshots/ts03-workload-route-removed.PNG)

**Workload EC2 connection failure**

![TS03 Workload EC2](screenshots/ts03-ec2-02-connection-failed.PNG)

**Shared EC2 unaffected**

![TS03 Shared EC2](screenshots/ts03-ec2-01-success.PNG)

### Root Cause

The Workload VPC route table no longer contained a route to the Shared VPC CIDR.

Although the peering connection remained active, traffic could not reach the centralized interface endpoints.

### Restoration

Restored the peering route and verified Session Manager connectivity and S3 access.

### What I Learned

An active VPC peering connection alone does not provide network connectivity. Appropriate routes must exist in both VPCs.

---

## TS04 — Remove Endpoint Security Group Inbound Rule

### Configuration Change

Removed the endpoint security group inbound rule allowing TCP port 443 from the Workload EC2 security group.

The inbound rule allowing traffic from the Shared EC2 security group remained unchanged.

### Expected Result

- Workload EC2 should lose connectivity to the interface endpoints.
- Shared EC2 should remain unaffected.

### Actual Result

The Workload EC2 failed to establish a new Session Manager connection.

The Shared EC2 continued accessing AWS services successfully.

### Screenshot Evidence

**Endpoint inbound rule removed**

![TS04 Endpoint Security Group](screenshots/ts04-endpoint-inbound-rule-removed.PNG)

**Workload EC2 connection failure**

![TS04 Workload EC2](screenshots/ts04-ec2-02-connection-failed.PNG)

**Shared EC2 unaffected**

![TS04 Shared EC2](screenshots/ts04-ec2-01-unaffected.PNG)

### Root Cause

The endpoint security group no longer allowed new inbound HTTPS connections from the Workload EC2 security group.

VPC peering and route table configurations remained unchanged.

### Restoration

Restored the inbound TCP port 443 rule and verified connectivity from both EC2 instances.

### What I Learned

Correct routing does not guarantee connectivity. Security groups must also allow the required traffic.

The SSM Agent initiates outbound connections to the interface endpoints. Inbound rules on the EC2 security groups are not required for Session Manager.

---

## TS07 — Remove S3 Private Hosted Zone Association

### Configuration Change

Removed the Workload VPC association from the following Route 53 private hosted zone:

` s3.ap-southeast-1.amazonaws.com `

The Shared VPC association remained unchanged.

### Expected Result

- Workload EC2 should no longer resolve the S3 hostname to the private endpoint IP.
- Workload EC2 S3 access should fail.
- Shared EC2 should remain unaffected.
- Session Manager connectivity should remain functional.

### Actual Result

The Workload EC2 resolved the S3 hostname to public IP addresses instead of the private interface endpoint IP.

S3 access failed with a connection timeout.

The Shared EC2 continued resolving the S3 hostname to `10.40.11.82` and accessing S3 successfully.

### Screenshot Evidence

**Workload VPC association removed**

![TS07 PHZ Association](screenshots/ts07-s3-phz-association-removed.PNG)

**Shared EC2**

![TS07 Shared EC2](screenshots/ts07-s3-phz-ec2-01.PNG)

**Workload EC2**

![TS07 Workload EC2](screenshots/ts07-s3-phz-ec2-02.PNG)

### Root Cause

Without the S3 private hosted zone association, the Workload VPC DNS resolver resolved the public S3 hostname to public IP addresses.

The Workload EC2 had no internet route or security group permission to access those public IP addresses.

### Restoration

Restored the Workload VPC association and verified private DNS resolution and S3 access from both instances.

### What I Learned

DNS resolution can succeed even when internet connectivity is unavailable.

Private hosted zone associations determine which VPCs can resolve the custom private DNS records.

VPC peering does not automatically share private hosted zones.

---

## TS08 — Interface Endpoint Private DNS Conflict

### Configuration Change

Changed the SSM interface endpoint configuration from:

```hcl
private_dns_enabled = false
```

To:

```hcl
private_dns_enabled = true
```

The existing custom SSM private hosted zone remained associated with both VPCs.

### Expected Result

AWS should reject the configuration because the same DNS domain already exists in the Shared VPC.

### Actual Result

Terraform apply failed with an InvalidParameter error indicating that a conflicting DNS domain already existed in the VPC.

### Screenshot Evidence

![TS08 Private DNS Conflict](screenshots/ts08-private-dns-conflict.PNG)

### Root Cause

Enabling private DNS on an interface endpoint creates an AWS-managed private DNS configuration.

The Shared VPC already had a custom private hosted zone for:

`ssm.ap-southeast-1.amazonaws.com`

AWS rejected the conflicting DNS namespace.

### Restoration

Changed `private_dns_enabled` back to `false`.

Verified that the SSM interface endpoint remained available and Terraform reported no changes.

### What I Learned

AWS-managed endpoint private DNS and custom private hosted zones can conflict when they use the same DNS namespace in the same VPC.

This test demonstrated a DNS configuration conflict rather than a runtime connectivity failure.

---

## TS09 — Disable Workload VPC DNS Support

### Configuration Change

Disabled DNS support in the Workload VPC:

```hcl
enable_dns_support = false
```

DNS hostnames remained enabled.

The Shared VPC DNS configuration remained unchanged.

### Expected Result

- Workload EC2 DNS resolution should fail.
- New Session Manager connections should fail.
- Workload EC2 S3 access should fail.
- Shared EC2 DNS resolution should remain functional.

### Actual Result

The Workload EC2 could not resolve the S3 hostname or public domain names.

An existing Session Manager session remained connected during the test, but establishing a new session failed with a DNS lookup timeout.

S3 access also failed.

The Shared EC2 continued resolving DNS names successfully.

### Screenshot Evidence

**Workload VPC DNS support disabled**

![TS09 DNS Support](screenshots/ts09-dns-support-disabled.PNG)

**Shared EC2 DNS resolution**

![TS09 Shared EC2](screenshots/ts09-dns-support-ec2-01.PNG)

**Workload EC2 DNS resolution failure**

![TS09 Workload EC2](screenshots/ts09-dns-support-ec2-02.PNG)

**Workload EC2 S3 access failure**

![TS09 S3 Access Failure](screenshots/ts09-dns-support-s3-access-failed-ec2-02.PNG)

**New Session Manager connection failure**

![TS09 Session Manager Failure](screenshots/ts09-new-ssm-session-failed-ec2-02.PNG)

### Root Cause

Disabling DNS support prevented the Workload EC2 from resolving AWS service hostnames through the Amazon-provided VPC DNS resolver.

The interface endpoints, private hosted zones, security groups and VPC peering remained unchanged.

The existing Session Manager session could continue using its established connection, while a new session required DNS resolution to establish a new data channel.

### Restoration

Restored DNS support:

```hcl
enable_dns_support = true
```

Verified successful DNS resolution, new Session Manager connections and S3 access from both EC2 instances.

### What I Learned

AmazonProvidedDNS is automatically provided by AWS for each VPC.

Creating private hosted zones does not create a new DNS resolver.

Private hosted zones provide DNS records, while VPC DNS support enables resolution through the Amazon-provided resolver.

DNS failures can affect multiple AWS services even when the underlying network connectivity remains available.

---

## Final Verification

After completing the troubleshooting scenarios, I restored the original working configuration.

I verified:

- Session Manager connectivity from both EC2 instances.
- Private DNS resolution.
- S3 access.
- Terraform configuration consistency.

The final Terraform plan reported:

```text
No changes. Your infrastructure matches the configuration.
```

## Key Learning Outcomes

Through this troubleshooting exercise, I learned how to identify different types of AWS connectivity and configuration issues.

| Layer | Troubleshooting Focus |
|---|---|
| IAM | AWS service permissions |
| Routing | Network path between VPCs |
| Security Groups | Allowed network traffic |
| Private Hosted Zones | Private DNS records and VPC associations |
| Endpoint Private DNS | DNS namespace conflicts |
| VPC DNS Support | DNS resolver functionality |

I also learned the importance of changing one configuration at a time, identifying the root cause and restoring the working configuration before proceeding to the next test.