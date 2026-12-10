resource "aws_vpc_peering_connection" "shared_workload" {
  vpc_id      = aws_vpc.shared.id
  peer_vpc_id = aws_vpc.workload.id
  auto_accept = true

  tags = {
    Name = "${var.project_name}-shared-workload-peering"
  }
}