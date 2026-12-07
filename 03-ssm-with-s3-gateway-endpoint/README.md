# Lab 03 - AWS SSM with Interface Endpoints and S3 Gateway Endpoint

## 1. Project Background

In Lab 01, I used a NAT Gateway to allow private EC2 instances to communicate with AWS Systems Manager.

In Lab 02, I removed the NAT Gateway and used VPC Interface Endpoints to access private EC2 instances through AWS Systems Manager without internet access.

In Lab 03, I extended the Lab 02 architecture by adding an S3 Gateway Endpoint. This allows private EC2 instances to download files from Amazon S3 without using the public internet.

## 2. Project Objectives

- Deploy two EC2 instances in private subnets using Terraform.
- Access private EC2 instances using AWS Systems Manager Session Manager.
- Configure SSM Interface Endpoints.
- Configure an S3 Gateway Endpoint.
- Download files from Amazon S3 using AWS Systems Manager Run Command.
- Verify that both EC2 instances remain isolated from the public internet.

## 3. Lab Components

| Component | Quantity |
|---|---:|
| VPC | 1 |
| Private Subnets | 2 |
| Private Route Table | 1 |
| EC2 Instances | 2 |
| Security Groups | 2 |
| IAM Role | 1 |
| IAM Instance Profile | 1 |
| SSM Interface Endpoint | 1 |
| SSMMessages Interface Endpoint | 1 |
| S3 Gateway Endpoint | 1 |
| S3 Bucket | 1 |
| NAT Gateway | 0 |
| Internet Gateway | 0 |

## 4. Architecture

![Lab 03 Architecture](diagrams/architecture.png)

The architecture consists of two private EC2 instances deployed across two Availability Zones in the Singapore region.

Both instances communicate with AWS Systems Manager through Interface Endpoints and access Amazon S3 through the S3 Gateway Endpoint.

## 5. Network Design

### VPC and Subnets

| Component | Configuration |
|---|---|
| AWS Region | ap-southeast-1 |
| VPC Name | cie-lab03-vpc |
| VPC CIDR | 10.30.0.0/16 |
| Private Subnet 01 | 10.30.11.0/24 |
| Private Subnet 02 | 10.30.12.0/24 |
| Availability Zone 01 | ap-southeast-1a |
| Availability Zone 02 | ap-southeast-1b |

### EC2 Instances

| Instance | Private IP | Instance Type | Operating System |
|---|---|---|---|
| cie-lab03-ec2-01 | 10.30.11.10 | t3.micro | Ubuntu 24.04 |
| cie-lab03-ec2-02 | 10.30.12.10 | t3.micro | Ubuntu 24.04 |

### VPC Endpoints

| Endpoint | Type | Private IP |
|---|---|---|
| SSM | Interface | 10.30.11.79 |
| SSMMessages | Interface | 10.30.11.98 |
| S3 | Gateway | Not required |

Both Interface Endpoints are deployed in Private Subnet 01.

### Private Route Table

| Destination | Target |
|---|---|
| 10.30.0.0/16 | Local |
| S3 Prefix List (pl-6fa54006) | S3 Gateway Endpoint |

Both private subnets are associated with the same private route table.

There is no default route to the internet.

### EC2 Security Group

| Direction | Protocol | Port | Destination |
|---|---|---|---|
| Inbound | None | None | None |
| Outbound | TCP | 443 | Endpoint Security Group |
| Outbound | TCP | 443 | S3 Prefix List |

### Interface Endpoint Security Group

| Direction | Protocol | Port | Source |
|---|---|---|---|
| Inbound | TCP | 443 | EC2 Security Group |
| Outbound | None | None | None |

The S3 Gateway Endpoint does not require its own security group.

## 6. What I Did

1. Created a VPC with two private subnets.
2. Created a shared private route table.
3. Configured EC2 and Interface Endpoint security groups.
4. Configured IAM permissions for AWS Systems Manager and S3 access.
5. Created SSM and SSMMessages Interface Endpoints.
6. Created an S3 Gateway Endpoint and associated it with the private route table.
7. Created an S3 bucket for storing the AWS CLI archive.
8. Deployed two private EC2 instances.
9. Uploaded the awscli.tar.gz file to Amazon S3.
10. Used AWS Systems Manager Run Command to download the file to both EC2 instances.
11. Verified SSM connectivity, S3 file downloads and internet isolation.

## 7. How It Works

### AWS Systems Manager Access

The SSM Agent running on each EC2 instance communicates with AWS Systems Manager through the SSM and SSMMessages Interface Endpoints using HTTPS on TCP port 443.

Private DNS allows the instances to resolve the AWS Systems Manager service names to the private IP addresses of the Interface Endpoints.

The administrator connects to AWS Systems Manager without directly connecting to the EC2 instances.

Communication path:

EC2 → Interface Endpoints → AWS Systems Manager

### Amazon S3 Access

When an EC2 instance sends a request to Amazon S3, the private route table matches the destination against the AWS-managed S3 Prefix List.

The traffic is forwarded through the S3 Gateway Endpoint instead of using an Internet Gateway or NAT Gateway.

Communication path:

EC2 → S3 Gateway Endpoint → Amazon S3

The EC2 security group allows HTTPS traffic to the S3 Prefix List. IAM permissions control access to the S3 objects.

## 8. Deployment

I used Terraform to deploy the AWS infrastructure.

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

After deployment, I verified the resources in the AWS Management Console.

## 9. Test Results

### Test 01 - SSM Managed Nodes

I verified that both EC2 instances were registered with AWS Systems Manager.

| Instance | Instance Status | Ping Status | Result |
|---|---|---|---|
| EC2-01 | Running | Online | PASS |
| EC2-02 | Running | Online | PASS |

Both instances were running SSM Agent version 3.3.4793.0.

![SSM Managed Nodes](screenshots/ssm-managed-nodes.PNG)

### Test 02 - Session Manager Access

I successfully connected to both private EC2 instances using AWS Systems Manager Session Manager from the AWS Management Console.

| Instance | Session Manager Access | Result |
|---|---|---|
| EC2-01 | Successful | PASS |
| EC2-02 | Successful | PASS |

**EC2-01**

![Session Manager EC2-01](screenshots/ssm-console-ec2-01.PNG)

**EC2-02**

![Session Manager EC2-02](screenshots/ssm-console-ec2-02.PNG)

### Test 03 - S3 Gateway Endpoint

I uploaded the awscli.tar.gz archive to Amazon S3 and used AWS Systems Manager Run Command to download the file to both private EC2 instances.

I used the following command document:

- Document: AWS-RunRemoteScript
- Source Type: S3
- Target: EC2-01 and EC2-02

I used the following command to verify the downloaded file:

```bash
ls -lh awscli.tar.gz
```

The command completed successfully on both instances.

| Instance | Downloaded File | File Size | Result |
|---|---|---|---|
| EC2-01 | awscli.tar.gz | 74 MB (displayed as 74M) | PASS |
| EC2-02 | awscli.tar.gz | 74 MB (displayed as 74M) | PASS |

**EC2-01**

![S3 Download EC2-01](screenshots/s3-download-ec2-01.PNG)

**EC2-02**

![S3 Download EC2-02](screenshots/s3-download-ec2-02.PNG)

This test demonstrated that both private EC2 instances could download files from Amazon S3 without internet access.

The purpose of this test was to verify S3 connectivity and file downloads, not to install the AWS CLI.

### Test 04 - Internet Isolation

I ran the following command on both EC2 instances:

```bash
curl -I --connect-timeout 10 https://www.google.com
```

Both connections timed out as expected.

| Instance | Internet Connectivity Test | Result |
|---|---|---|
| EC2-01 | Connection Timeout | PASS |
| EC2-02 | Connection Timeout | PASS |

**EC2-01**

![Internet Isolation EC2-01](screenshots/internet-isolation-ec2-01.PNG)

**EC2-02**

![Internet Isolation EC2-02](screenshots/internet-isolation-ec2-02.PNG)

The test results were consistent with the private network design.

### Overall Test Results

| Test | EC2-01 | EC2-02 |
|---|---|---|
| SSM Managed Node | PASS | PASS |
| Session Manager Access | PASS | PASS |
| S3 File Download | PASS | PASS |
| Internet Isolation | PASS | PASS |

## 10. What I Learned

- How to configure an S3 Gateway Endpoint using Terraform.
- The difference between Interface Endpoints and Gateway Endpoints.
- How AWS-managed Prefix Lists work.
- How an S3 Gateway Endpoint uses a route table instead of a private IP address.
- How to configure EC2 security group outbound rules for Amazon S3.
- How to download files from Amazon S3 using AWS Systems Manager Run Command.
- How private EC2 instances can access supported AWS services without internet access.
- An S3 Gateway Endpoint does not have an additional hourly or data processing charge, although normal S3 charges still apply.

## 11. Cleanup

After completing the lab, the following commands will be used to remove the Terraform-managed AWS resources:

```bash
terraform plan -destroy
terraform destroy
terraform state list
```

Any remaining S3 objects or resources created outside Terraform must also be checked and removed if they are no longer required.

The Terraform state and AWS Management Console will be checked after cleanup.