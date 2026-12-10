resource "aws_route_table" "shared_private" {
  vpc_id = aws_vpc.shared.id

  tags = {
    Name = "${var.project_name}-shared-private-rt"
  }
}

resource "aws_route" "shared_to_workload" {
  route_table_id            = aws_route_table.shared_private.id
  destination_cidr_block    = var.workload_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.shared_workload.id
}

resource "aws_route_table_association" "shared_private" {
  subnet_id      = aws_subnet.shared_private.id
  route_table_id = aws_route_table.shared_private.id
}
resource "aws_route_table" "workload_private" {
  vpc_id = aws_vpc.workload.id

  tags = {
    Name = "${var.project_name}-workload-private-rt"
  }
}

resource "aws_route" "workload_to_shared" {
  route_table_id            = aws_route_table.workload_private.id
  destination_cidr_block    = var.shared_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.shared_workload.id
}

resource "aws_route_table_association" "workload_private" {
  subnet_id      = aws_subnet.workload_private.id
  route_table_id = aws_route_table.workload_private.id
}
