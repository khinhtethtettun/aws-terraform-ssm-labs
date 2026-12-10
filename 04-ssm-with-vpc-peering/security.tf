# Shared EC2 Security Group
resource "aws_security_group" "shared_ec2" {
  name        = "${var.project_name}-shared-ec2-sg"
  description = "Security group for Shared VPC EC2"
  vpc_id      = aws_vpc.shared.id

  tags = {
    Name = "${var.project_name}-shared-ec2-sg"
  }
}

# Workload EC2 Security Group
resource "aws_security_group" "workload_ec2" {
  name        = "${var.project_name}-workload-ec2-sg"
  description = "Security group for Workload VPC EC2"
  vpc_id      = aws_vpc.workload.id

  tags = {
    Name = "${var.project_name}-workload-ec2-sg"
  }
}

# Centralized Endpoint Security Group
resource "aws_security_group" "endpoint" {
  name        = "${var.project_name}-endpoint-sg"
  description = "Security group for centralized interface endpoints"
  vpc_id      = aws_vpc.shared.id

  tags = {
    Name = "${var.project_name}-endpoint-sg"
  }
}
# Shared EC2 outbound HTTPS to endpoints
resource "aws_vpc_security_group_egress_rule" "shared_ec2_https" {
  security_group_id            = aws_security_group.shared_ec2.id
  referenced_security_group_id = aws_security_group.endpoint.id
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}

# Workload EC2 outbound HTTPS to endpoints
resource "aws_vpc_security_group_egress_rule" "workload_ec2_https" {
  security_group_id            = aws_security_group.workload_ec2.id
  referenced_security_group_id = aws_security_group.endpoint.id
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}
# Endpoint inbound HTTPS from Shared EC2
resource "aws_vpc_security_group_ingress_rule" "endpoint_from_shared" {
  security_group_id            = aws_security_group.endpoint.id
  referenced_security_group_id = aws_security_group.shared_ec2.id
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}

# Endpoint inbound HTTPS from Workload EC2
resource "aws_vpc_security_group_ingress_rule" "endpoint_from_workload" {
  security_group_id            = aws_security_group.endpoint.id
  referenced_security_group_id = aws_security_group.workload_ec2.id
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}