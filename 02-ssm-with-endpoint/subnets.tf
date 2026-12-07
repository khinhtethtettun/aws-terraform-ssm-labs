#############################################################
# Private Subnet 01
#############################################################

resource "aws_subnet" "private01" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_cidr[0]
  availability_zone       = "${var.region}a"
  map_public_ip_on_launch = false

  tags = {
    Name        = "${var.prefix}-private-subnet-01"
    Environment = var.environment
  }
}

#############################################################
# Private Subnet 02
#############################################################

resource "aws_subnet" "private02" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_cidr[1]
  availability_zone       = "${var.region}b"
  map_public_ip_on_launch = false

  tags = {
    Name        = "${var.prefix}-private-subnet-02"
    Environment = var.environment
  }
}