# Private EC2 Access Using AWS SSM Without VPC Endpoints

## Project Background

The main purpose of this project is to understand how private EC2 instances can communicate with AWS Systems Manager through a NAT Gateway and an Internet Gateway without VPC endpoints.

## Project Objectives

- Learn how to provision AWS infrastructure using Terraform.
- Understand VPC, public subnets, private subnets, and route tables.
- Understand how NAT Gateway and Internet Gateway work together.
- Learn how IAM roles and Security Groups support SSM connectivity.
- Deploy EC2 instances without public IP addresses.
- Access private EC2 instances without SSH keys or inbound rules.
- Verify SSM connectivity using both the AWS Management Console and AWS CLI.

## Lab Components

| Component | Configuration |
|---|---|
| Cloud Provider | AWS |
| Region | Singapore (ap-southeast-1) |
| Infrastructure as Code | Terraform |
| Operating System | Ubuntu 24.04 LTS |
| EC2 Instance Type | t3.micro |
| Availability Zones | ap-southeast-1a, ap-southeast-1b |
| Remote Access | AWS SSM Session Manager |

## Architecture

![AWS SSM Architecture](diagrams/architecture.png)

The architecture consists of one VPC across two Availability Zones,
with two public subnets and two private subnets.

Both private EC2 instances communicate with AWS Systems Manager
through a shared NAT Gateway and Internet Gateway using HTTPS
(TCP port 443), without VPC endpoints.

## Network Design

### VPC

| Component | Configuration |
|---|---|
| VPC Name | cie-lab01-vpc |
| VPC CIDR | 10.100.0.0/16 |
| Region | ap-southeast-1 |
| DNS Support | Enabled |
| DNS Hostnames | Enabled |

### Subnets

| Subnet | Availability Zone | CIDR |
|---|---|---|
| Public Subnet 01 | ap-southeast-1a | 10.100.1.0/24 |
| Public Subnet 02 | ap-southeast-1b | 10.100.2.0/24 |
| Private Subnet 01 | ap-southeast-1a | 10.100.11.0/24 |
| Private Subnet 02 | ap-southeast-1b | 10.100.12.0/24 |

### Public Route Table

| Destination | Target |
|---|---|
| 10.100.0.0/16 | Local |
| 0.0.0.0/0 | Internet Gateway |

### Private Route Table

| Destination | Target |
|---|---|
| 10.100.0.0/16 | Local |
| 0.0.0.0/0 | NAT Gateway |

I used one NAT Gateway in Public Subnet 01 to reduce
lab costs. Both private subnets share the same NAT
Gateway for outbound connectivity.

### EC2 Instances

| Instance | Private IP | Public IP |
|---|---|---|
| cie-lab01-ec2-01 | 10.100.11.10 | None |
| cie-lab01-ec2-02 | 10.100.12.10 | None |

## How It Works

1. The SSM Agent runs on both private EC2 instances.

2. The EC2 instances use the AWS DNS resolver to
   resolve AWS Systems Manager endpoint domain names.

3. The private route table directs outbound traffic
   to the NAT Gateway in Public Subnet 01.

4. The NAT Gateway uses its Elastic IP and the
   Internet Gateway to provide outbound connectivity.

5. The SSM Agent establishes secure outbound
   connections to AWS Systems Manager using HTTPS
   on TCP port 443.

6. The IAM role provides the required permissions
   for the EC2 instances to communicate with
   AWS Systems Manager.

7. I connect to AWS Systems Manager using either
   the AWS Management Console or AWS CLI.

8. Session Manager establishes an interactive
   shell session through the encrypted channels.

### Traffic Flow

Private EC2 → NAT Gateway → Internet Gateway
→ AWS Systems Manager

### Security

- No public IP addresses on EC2 instances.
- No inbound Security Group rules.
- No inbound SSH port 22.
- No SSH key pairs required for Session Manager.
- Outbound HTTPS on TCP port 443.
- IAM-based authentication and authorization.
- No VPC endpoints.

## Deployment

### Prerequisites

- AWS account
- AWS IAM credentials with the required permissions
- Terraform installed
- AWS CLI installed and configured
- Session Manager Plugin installed
- Git installed

### Step 1: Verify AWS Credentials

```bash
aws sts get-caller-identity
```

### Step 2: Initialize Terraform

```bash
terraform init
```

### Step 3: Format Terraform Configuration

```bash
terraform fmt
```

### Step 4: Validate Terraform Configuration

```bash
terraform validate
```

### Step 5: Review the Deployment Plan

```bash
terraform plan
```

### Step 6: Deploy the Infrastructure

```bash
terraform apply
```

Review the planned resources and enter `yes` to confirm.

### Step 7: Verify AWS Resources

After deployment, I verified the following resources
in the AWS Management Console:

- VPC and subnets
- Internet Gateway
- NAT Gateway and Elastic IP
- Route tables and subnet associations
- Security Group
- IAM role and instance profile
- EC2 instances
- Systems Manager managed nodes

## Test Results

### Test 1: AWS Systems Manager Managed Nodes

I verified that both private EC2 instances were
registered as managed nodes in AWS Systems Manager.

| Instance | Private IP | SSM Status |
|---|---|---|
| cie-lab01-ec2-01 | 10.100.11.10 | Online |
| cie-lab01-ec2-02 | 10.100.12.10 | Online |
![SSM Managed Nodes](screenshots/ssm-managed-nodes.png.PNG)

Result: Successful

### Test 2: AWS Management Console

I successfully connected to EC2-01 using Session
Manager through the AWS Management Console without
using SSH or a public IP address.

I used the following commands to verify the instance:

```bash
whoami
hostname
hostname -I
cat /etc/os-release
sudo snap services amazon-ssm-agent
```

Result: Successful


![SSM Console Session](screenshots/ssm-console.png)

### Test 3: AWS CLI

I installed the Session Manager Plugin on my CLD
server and connected to both private EC2 instances
using the AWS CLI.

```bash
aws ssm start-session \
  --target <instance-id> \
  --region ap-southeast-1
```

After connecting, I verified the session using:

```bash
whoami
hostname
hostname -I
```

| Verification | EC2-01 | EC2-02 |
|---|---|---|
| SSM Connection | Successful | Successful |
| Session User | ssm-user | ssm-user |
| Private IP | 10.100.11.10 | 10.100.12.10 |

#### EC2-01 CLI Session

![EC2-01 CLI Session](screenshots/ssm-cli-ec2-01.png)

#### EC2-02 CLI Session

![EC2-02 CLI Session](screenshots/ssm-cli-ec2-02.PNG)

### Test Summary

Both private EC2 instances were successfully accessed
through AWS Systems Manager without public IP addresses,
inbound SSH rules, a bastion host, or VPC endpoints.

## Cleanup

After completing the lab and verifying SSM connectivity,
the AWS resources can be removed using Terraform.

### Step 1: Review Existing Resources

```bash
terraform state list
```

### Step 2: Review the Destruction Plan

```bash
terraform plan -destroy
```

### Step 3: Destroy the Infrastructure

```bash
terraform destroy
```

Review the resources and enter `yes` to confirm.

### Step 4: Verify Resource Removal

Check the AWS Management Console to ensure that
all resources created for this lab have been removed.

- EC2 instances
- EBS volumes
- NAT Gateway
- Elastic IP address
- Internet Gateway
- Route tables
- Subnets
- Security Group
- IAM role and instance profile
- VPC

Cleaning up unused AWS resources is important
to avoid unnecessary cloud infrastructure charges.
