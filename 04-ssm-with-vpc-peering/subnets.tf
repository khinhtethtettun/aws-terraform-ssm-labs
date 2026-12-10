resource "aws_subnet" "shared_private" {
  vpc_id                  = aws_vpc.shared.id
  cidr_block              = var.shared_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-shared-private-subnet"
  }
}

resource "aws_subnet" "workload_private" {
  vpc_id                  = aws_vpc.workload.id
  cidr_block              = var.workload_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-workload-private-subnet"
  }
}