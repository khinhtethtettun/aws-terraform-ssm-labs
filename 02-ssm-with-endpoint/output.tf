#############################################################
# VPC ID
#############################################################

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

#############################################################
# Private Subnet IDs
#############################################################

output "private_subnet_ids" {
  description = "Private subnet IDs"

  value = {
    subnet01 = aws_subnet.private01.id
    subnet02 = aws_subnet.private02.id
  }
}

#############################################################
# EC2 Instance IDs
#############################################################

output "instance_ids" {
  description = "Instance IDs for Session Manager access"

  value = {
    instance01 = aws_instance.private01.id
    instance02 = aws_instance.private02.id
  }
}

#############################################################
# EC2 Private IP Addresses
#############################################################

output "instance_private_ips" {
  description = "Private IP addresses of EC2 instances"

  value = {
    instance01 = aws_instance.private01.private_ip
    instance02 = aws_instance.private02.private_ip
  }
}

#############################################################
# Session Manager IAM Role ARN
#############################################################

output "session_manager_role_arn" {
  description = "IAM Role ARN for Session Manager"
  value       = aws_iam_role.session_manager_role.arn
}

#############################################################
# VPC Endpoint IDs
#############################################################

output "vpc_endpoints" {
  description = "Interface VPC Endpoint IDs"

  value = {
    ssm          = aws_vpc_endpoint.ssm.id
    ssm_messages = aws_vpc_endpoint.ssm_messages.id
  }
}

#############################################################
# Session Manager CLI Commands
#############################################################

output "session_manager_commands" {
  description = "AWS CLI commands to connect to EC2 instances"

  value = {
    instance01 = "aws ssm start-session --target ${aws_instance.private01.id} --region ${var.region}"
    instance02 = "aws ssm start-session --target ${aws_instance.private02.id} --region ${var.region}"
  }
}