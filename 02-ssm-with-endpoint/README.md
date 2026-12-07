# Lab 02 — AWS Systems Manager Session Manager with VPC Interface Endpoints

## 1. Project Background

 I wanted to understand how private EC2 instances can communicate with AWS Systems Manager without internet connectivity by using VPC Interface Endpoints and AWS PrivateLink.

## 2. Project Objectives

- Deploy AWS infrastructure using Terraform.
- Deploy two private EC2 instances across two Availability Zones.
- Configure SSM and SSMMessages Interface Endpoints.
- Share the Interface Endpoints between both private subnets.
- Configure Security Groups and IAM permissions.
- Access private EC2 instances through AWS Console and AWS CLI.
- Verify private DNS resolution and cross-AZ connectivity.
- Verify internet isolation.

## 3. Lab Components

| Component | Configuration |
|---|---|
| AWS Region | ap-southeast-1 (Singapore) |
| VPC | cie-lab02-vpc |
| Availability Zones | ap-southeast-1a, ap-southeast-1b |
| Private Subnets | 2 |
| EC2 Instances | 2 |
| Instance Type | t3.micro |
| Operating System | Ubuntu 24.04 LTS |
| Interface Endpoints | SSM and SSMMessages |
| Endpoint ENIs | 2 |
| Custom Security Groups | 2 |
| IAM Role | cie-lab02-ssm-role |
| IAM Policy | AmazonSSMManagedInstanceCore |
| Infrastructure as Code | Terraform |
| Remote Access | AWS Session Manager |

## 4. Architecture

![Lab 02 Architecture](diagrams/architecture.png)

Both EC2 instances are deployed in private subnets without public IP addresses.

The SSM and SSMMessages Interface Endpoints are deployed in Private Subnet 01 and shared by both EC2 instances.

No public subnet, Internet Gateway, NAT Gateway or bastion host is deployed in this lab.

## 5. Network Design

### VPC and Subnets

| Resource | CIDR | Availability Zone |
|---|---|---|
| VPC | 10.200.0.0/16 | Singapore Region |
| Private Subnet 01 | 10.200.11.0/24 | ap-southeast-1a |
| Private Subnet 02 | 10.200.12.0/24 | ap-southeast-1b |

### EC2 Instances

| Instance Name | Private IP |
|---|---|
| cie-lab02-ec2-01 | 10.200.11.10 |
| cie-lab02-ec2-02 | 10.200.12.10 |

### Interface Endpoints

| Endpoint | Private IP | Location |
|---|---|---|
| SSM | 10.200.11.86 | Private Subnet 01 |
| SSMMessages | 10.200.11.57 | Private Subnet 01 |

The endpoint private IP addresses were automatically assigned by AWS during deployment.

Both EC2 instances communicate with the same two endpoint ENIs.

### Private Route Table

Both private subnets are associated with the same private route table.

| Destination | Target |
|---|---|
| 10.200.0.0/16 | local |

The local route allows traffic between resources within the VPC. There is no default route to the internet.

### Security Groups

| Security Group | Direction | Protocol / Port | Source / Destination |
|---|---|---|---|
| EC2 SG | Inbound | None | None |
| EC2 SG | Outbound | TCP 443 | Endpoint SG |
| Endpoint SG | Inbound | TCP 443 | EC2 SG |
| Endpoint SG | Outbound | None | None |

Security Groups are stateful, so response traffic for allowed connections is automatically permitted.

### IAM Configuration

| Component | Name |
|---|---|
| IAM Role | cie-lab02-ssm-role |
| Instance Profile | cie-lab02-ssm-profile |
| Managed Policy | AmazonSSMManagedInstanceCore |
| Trusted Service | ec2.amazonaws.com |

The IAM role provides the permissions required for the SSM Agent to communicate with AWS Systems Manager.

## 6. What I Did

1. Created Terraform provider and variable configurations.
2. Created a VPC with DNS support and DNS hostnames enabled.
3. Created two private subnets across two Availability Zones.
4. Created a shared private route table and subnet associations.
5. Configured EC2 and Interface Endpoint Security Groups.
6. Created an IAM role, policy attachment and instance profile.
7. Created SSM and SSMMessages Interface Endpoints with private DNS enabled.
8. Retrieved the Ubuntu AMI using a Terraform data source.
9. Deployed two private EC2 instances.
10. Configured Terraform outputs.
11. Verified the deployed resources through the AWS Console.
12. Tested Session Manager connectivity through AWS Console and AWS CLI.
13. Verified private DNS resolution, SSM Agent status and internet isolation.

## 7. How It Works

### SSM Agent Communication

The SSM Agent running on each EC2 instance initiates outbound HTTPS connections on TCP port 443.

The agent uses the standard AWS service DNS names:

- ssm.ap-southeast-1.amazonaws.com
- ssmmessages.ap-southeast-1.amazonaws.com

Because private DNS is enabled on the Interface Endpoints, these service names resolve to the private IP addresses of the endpoint ENIs.

The EC2 instances do not need to know the VPC Endpoint IDs or ENI IDs directly.

The traffic reaches AWS Systems Manager through AWS PrivateLink without passing through the public internet.

### Session Manager Access

When I start a Session Manager session through the AWS Console or AWS CLI, I communicate with the AWS Systems Manager service.

AWS Systems Manager uses the communication channels established by the SSM Agent to provide remote shell access to the EC2 instances.

No inbound SSH connection or public IP address is required.

### Cross-AZ Communication

Both Interface Endpoints are located in Private Subnet 01 in ap-southeast-1a.

EC2-02, located in ap-southeast-1b, communicates with the same endpoint ENIs using the VPC local route.

I selected this shared endpoint design to reduce the number of endpoint ENIs and the cost of the lab.

This design depends on the Availability Zone where the endpoints are deployed and may incur cross-AZ data transfer charges.

## 8. Deployment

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

Verify Terraform state and outputs:

```bash
terraform state list
terraform output
```

Display the Session Manager connection commands:

```bash
terraform output session_manager_commands
```

## 9. Test Results

### 9.1 — SSM Managed Nodes

Both EC2 instances were successfully registered with AWS Systems Manager and showed an Online status.

![SSM Managed Nodes](screenshots/ssm-managed-nodes.PNG)

### 9.2 — AWS Console Connectivity

I successfully accessed both private EC2 instances using Session Manager through the AWS Console.

**EC2-01**

![EC2-01 Console Session](screenshots/ssm-console-ec2-01.png)

**EC2-02**

![EC2-02 Console Session](screenshots/ssm-console-ec2-02.PNG)

### 9.3 — AWS CLI Connectivity

I successfully accessed both private EC2 instances using the AWS CLI and Session Manager plugin.

**EC2-01**

![EC2-01 CLI Session](screenshots/ssm-cli-ec2-01.PNG)

**EC2-02**

![EC2-02 CLI Session](screenshots/ssm-cli-ec2-02.PNG)

### 9.4 — Private DNS Verification

I used the following commands to verify private DNS resolution:

```bash
nslookup ssm.ap-southeast-1.amazonaws.com
nslookup ssmmessages.ap-southeast-1.amazonaws.com
```

| DNS Name | Resolved Private IP |
|---|---|
| ssm.ap-southeast-1.amazonaws.com | 10.200.11.86 |
| ssmmessages.ap-southeast-1.amazonaws.com | 10.200.11.57 |

**EC2-01**

![EC2-01 Private DNS](screenshots/ssm-private-dns-ec2-01.PNG)

**EC2-02**

![EC2-02 Private DNS](screenshots/ssm-private-dns-ec2-02.PNG)

**EC2-02 Console DNS Verification**

![EC2-02 Console Private DNS](screenshots/ssm-console_private-dns-ec2-02.PNG)

The results confirmed that both EC2 instances resolved the AWS service names to the same endpoint private IP addresses.

### 9.5 — VPC DNS Resolver Verification

I used the following command to verify the DNS resolver configuration:

```bash
resolvectl status
```

The VPC DNS resolver address was 10.200.0.2.

![VPC DNS Resolver](screenshots/vpc-dns-resolver.PNG)

### 9.6 — SSM Agent Verification

I verified the SSM Agent service status and installed version.

```bash
sudo snap services amazon-ssm-agent
snap list amazon-ssm-agent
```

**EC2-01**

![EC2-01 SSM Agent](screenshots/ssm-agent-ec2-01.PNG)

**EC2-02**

![EC2-02 SSM Agent](screenshots/ssm-agent-ec2-02.PNG)

### 9.7 — Internet Isolation Verification

I tested internet connectivity from both EC2 instances using the following command:

```bash
curl -I --connect-timeout 10 https://www.google.com
```

**EC2-01**

![EC2-01 Internet Isolation](screenshots/internet-isolation-ec2-01.PNG)

**EC2-02**

![EC2-02 Internet Isolation](screenshots/internet-isolation-ec2-02.PNG)

Both connections timed out while the Session Manager sessions remained connected.

These results demonstrated that Session Manager worked even though the tested public internet destination was unreachable.

## 10. What I Learned

- How AWS PrivateLink provides private connectivity to AWS services.
- The difference between a VPC Interface Endpoint and an Endpoint ENI.
- The different purposes of SSM and SSMMessages endpoints.
- How private DNS resolves AWS service names to private IP addresses.
- Why EC2 instances do not need to reference VPC Endpoint IDs directly.
- How EC2 instances in different Availability Zones can share Interface Endpoints.
- How the VPC local route allows communication between private subnets.
- How Security Group references control network access.
- How stateful Security Groups allow response traffic.
- How IAM permissions and network connectivity work together.
- How Session Manager provides remote access without inbound SSH or internet connectivity.
- How Interface Endpoint placement affects cost and availability.
- How Terraform outputs provide useful information about deployed resources.

## 11. Cleanup

To avoid unnecessary AWS charges, the lab infrastructure can be removed using Terraform after testing and documentation are completed.

```bash
terraform destroy
```

Verify that no resources remain in the Terraform state:

```bash
terraform state list
```