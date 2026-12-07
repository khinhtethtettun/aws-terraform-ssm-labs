#############################################################
# VPC
#############################################################

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_address_space
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.prefix}-vpc"
    Environment = var.environment
  }
}