#############################################################
# EC2 Security Group
#############################################################

resource "aws_security_group" "ssm" {
  name        = "${var.prefix}-ssm-sg"
  description = "Security group for private EC2 instances"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name        = "${var.prefix}-ssm-sg"
    Environment = var.environment
  }
}

#############################################################
# VPC Endpoint Security Group
#############################################################

resource "aws_security_group" "endpoint" {
  name        = "${var.prefix}-endpoint-sg"
  description = "Security group for interface VPC endpoints"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name        = "${var.prefix}-endpoint-sg"
    Environment = var.environment
  }
}

#############################################################
# EC2 Outbound HTTPS Rule
#############################################################

resource "aws_vpc_security_group_egress_rule" "ssm_https" {
  security_group_id            = aws_security_group.ssm.id
  referenced_security_group_id = aws_security_group.endpoint.id
  description                  = "Allow HTTPS to VPC endpoints"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}

#############################################################
# Endpoint Inbound HTTPS Rule
#############################################################

resource "aws_vpc_security_group_ingress_rule" "endpoint_https" {
  security_group_id            = aws_security_group.endpoint.id
  referenced_security_group_id = aws_security_group.ssm.id
  description                  = "Allow HTTPS from private EC2 instances"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}