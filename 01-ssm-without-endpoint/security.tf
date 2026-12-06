resource "aws_security_group" "ssm" {
  name        = "${var.prefix}-ssm-sg"
  description = "Security group for SSM managed EC2"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name        = "${var.prefix}-ssm-sg"
    Environment = var.environment
  }
}

resource "aws_vpc_security_group_egress_rule" "ssm_https" {
  security_group_id = aws_security_group.ssm.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}