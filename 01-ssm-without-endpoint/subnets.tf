##################################################
# Public Subnets
##################################################

resource "aws_subnet" "public01" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.public_subnet_cidr[0]
  availability_zone = "${var.region}a"

  tags = {
    Name = "${var.prefix}-public-subnet01"
  }
}

resource "aws_subnet" "public02" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.public_subnet_cidr[1]
  availability_zone = "${var.region}b"

  tags = {
    Name = "${var.prefix}-public-subnet02"
  }
}

##################################################
# Private Subnets
##################################################

resource "aws_subnet" "private01" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnet_cidr[0]
  availability_zone = "${var.region}a"

  tags = {
    Name = "${var.prefix}-private-subnet01"
  }
}

resource "aws_subnet" "private02" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnet_cidr[1]
  availability_zone = "${var.region}b"

  tags = {
    Name = "${var.prefix}-private-subnet02"
  }
}