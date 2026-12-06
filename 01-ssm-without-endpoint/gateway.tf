resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.prefix}-igw"
  }
}
##################################################
# Elastic IP
##################################################

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = "${var.prefix}-nat-eip"
  }
}

##################################################
# NAT Gateway
##################################################

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public01.id

  depends_on = [aws_internet_gateway.main]

  tags = {
    Name = "${var.prefix}-nat-gw"
  }
}