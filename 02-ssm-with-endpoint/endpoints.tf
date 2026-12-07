#############################################################
# SSM Interface VPC Endpoint
#############################################################

resource "aws_vpc_endpoint" "ssm" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${var.region}.ssm"
  vpc_endpoint_type = "Interface"

  subnet_ids = [
    aws_subnet.private01.id
  ]

  security_group_ids = [
    aws_security_group.endpoint.id
  ]

  private_dns_enabled = true

  tags = {
    Name        = "${var.prefix}-ssm-endpoint"
    Environment = var.environment
  }
}

#############################################################
# SSMMessages Interface VPC Endpoint
#############################################################

resource "aws_vpc_endpoint" "ssm_messages" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${var.region}.ssmmessages"
  vpc_endpoint_type = "Interface"

  subnet_ids = [
    aws_subnet.private01.id
  ]

  security_group_ids = [
    aws_security_group.endpoint.id
  ]

  private_dns_enabled = true

  tags = {
    Name        = "${var.prefix}-ssmmessages-endpoint"
    Environment = var.environment
  }
}