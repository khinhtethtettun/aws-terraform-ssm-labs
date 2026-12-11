# Lab04 — AWS Systems Manager with VPC Peering

## Project Background

In this lab, I extended the architecture to two separate VPCs connected through VPC peering. Instead of creating interface endpoints in each VPC, I centralized the endpoints in a Shared VPC and allowed EC2 instances from both VPCs to access AWS services privately.

## Objectives

- Connect two private VPCs using VPC peering.
- Centralize interface VPC endpoints in the Shared VPC.
- Access private EC2 instances using AWS Systems Manager Session Manager.
- Configure Route 53 private hosted zones for both VPCs.
- Access Amazon S3 through a shared interface endpoint.
- Implement restricted security groups and IAM permissions.
- Understand and troubleshoot connectivity, DNS and permission issues.
- Deploy and manage infrastructure using Terraform.

## Architecture Diagram

![Lab04 Architecture](diagrams/architecture.png)

## AWS Components

- Amazon VPC
- Private Subnets
- VPC Peering
- Route Tables
- Security Groups
- Amazon EC2
- Interface VPC Endpoints
- AWS Systems Manager
- AWS IAM
- Amazon Route 53
- Amazon S3

## Network Design

**AWS Region:** Singapore (ap-southeast-1)

| Component | Shared VPC | Workload VPC |
|---|---|---|
| VPC CIDR | 10.40.0.0/16 | 10.50.0.0/16 |
| Private Subnet | 10.40.11.0/24 | 10.50.11.0/24 |
| Availability Zone | ap-southeast-1a | ap-southeast-1a |
| EC2 Private IP | 10.40.11.10 | 10.50.11.10 |
| DNS Resolver | 10.40.0.2 | 10.50.0.2 |

Both EC2 instances use Ubuntu 24.04 and t3.micro.

The architecture does not use an Internet Gateway, NAT Gateway, public IP addresses or inbound SSH access.

### VPC Peering and Routing

**Shared VPC Route Table**

| Destination | Target |
|---|---|
| 10.40.0.0/16 | Local |
| 10.50.0.0/16 | VPC Peering |

**Workload VPC Route Table**

| Destination | Target |
|---|---|
| 10.50.0.0/16 | Local |
| 10.40.0.0/16 | VPC Peering |

### Centralized Interface Endpoints

All three interface endpoints are deployed in the Shared VPC.

| Endpoint | Private IP |
|---|---|
| SSM | 10.40.11.74 |
| SSMMessages | 10.40.11.165 |
| S3 | 10.40.11.82 |

Private DNS is disabled on all three interface endpoints because custom Route 53 private hosted zones are used.

### Security Groups

| Security Group | Inbound | Outbound |
|---|---|---|
| Shared EC2 SG | None | TCP 443 to Endpoint SG |
| Workload EC2 SG | None | TCP 443 to Endpoint SG |
| Endpoint SG | TCP 443 from both EC2 SGs | None |

Security groups are stateful, allowing response traffic for established connections.

### IAM Configuration

Each EC2 instance has its own IAM role and instance profile.

Both IAM roles use the following permission policies:

- AmazonSSMManagedInstanceCore
- cie-lab04-s3-access-policy

The custom S3 policy allows:

- s3:ListBucket
- s3:GetObject
- s3:PutObject

S3 permissions are restricted to the lab bucket and its objects as appropriate.

### Route 53 Private Hosted Zones

Three private hosted zones are associated with both VPCs.

| Private Hosted Zone | Resolved Endpoint IP |
|---|---|
| ssm.ap-southeast-1.amazonaws.com | 10.40.11.74 |
| ssmmessages.ap-southeast-1.amazonaws.com | 10.40.11.165 |
| s3.ap-southeast-1.amazonaws.com | 10.40.11.82 |

Four A Alias records are configured, including the wildcard record:

`*.s3.ap-southeast-1.amazonaws.com`

The Alias records target the interface endpoint DNS names rather than hardcoded private IP addresses.

DNS support and DNS hostnames are enabled in both VPCs.

### Amazon S3

Both EC2 instances access the S3 bucket through the centralized S3 interface endpoint.

The following objects are used for functional testing:

- installers/awscli.tar.gz
- hellocloud.txt
- ec2-01-upload.txt
- ec2-02-upload.txt

## How It Works

### Systems Manager Connectivity

The SSM Agent on each EC2 instance initiates outbound HTTPS connections to the SSM and SSMMessages interface endpoints.

The Shared EC2 uses local VPC routing, while the Workload EC2 accesses the endpoints through VPC peering.

The administrator connects to AWS Systems Manager without directly connecting to the private EC2 instances.

### DNS Resolution

Each EC2 instance uses its own Amazon-provided VPC DNS resolver.

The associated Route 53 private hosted zones allow both instances to resolve AWS service hostnames to the centralized interface endpoint private IP addresses.

DNS queries do not need to cross the VPC peering connection. The subsequent HTTPS traffic from the Workload EC2 crosses the peering connection.

### Private S3 Access

I uploaded the AWS CLI installation package to Amazon S3 and used Systems Manager Run Command to download it to both private EC2 instances.

After installing AWS CLI, I verified that both instances could list, download and upload S3 objects without internet access.

## Terraform Deployment

Initialize Terraform:

```bash
terraform init
```

Format and validate the configuration:

```bash
terraform fmt
terraform validate
```

Review the execution plan:

```bash
terraform plan
```

Deploy the infrastructure:

```bash
terraform apply
```

## Functional Verification

I verified the following functionality on both EC2 instances:

- Systems Manager managed node registration.
- Session Manager connectivity.
- Private DNS resolution.
- AWS CLI installation without internet access.
- S3 object listing, downloading and uploading.
- Internet isolation.

Functional testing screenshots are available in the [screenshots](screenshots/) directory.

## Troubleshooting

I intentionally introduced configuration issues to understand how IAM permissions, routing, security groups and DNS settings affect private AWS service connectivity.

Each performed troubleshooting scenario was restored, and the working configuration was verified again.

Detailed troubleshooting results are available in [TROUBLESHOOTING.md](TROUBLESHOOTING.md).

## What I Learned

- How to centralize interface endpoints across peered VPCs.
- How VPC peering and route tables work together.
- How to reference security groups across peered VPCs in the same region.
- How Route 53 private hosted zones provide private DNS resolution across multiple VPCs.
- The difference between AmazonProvidedDNS and custom private hosted zones.
- The difference between S3 gateway endpoints and interface endpoints.
- How to access and manage private EC2 instances without internet connectivity.
- How to install AWS CLI using Systems Manager and Amazon S3.
- How to identify IAM, routing, security group and DNS issues independently.

## Cleanup

To avoid unnecessary AWS charges, destroy the infrastructure after completing the lab.

```bash
terraform destroy
```

Verify that no resources remain in the Terraform state:

```bash
terraform state list
```

Finally, verify resource removal in the AWS Management Console.