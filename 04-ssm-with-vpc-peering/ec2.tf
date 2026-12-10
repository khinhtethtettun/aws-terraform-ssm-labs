resource "aws_instance" "shared" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.shared_private.id
  private_ip                  = "10.40.11.10"
  associate_public_ip_address = false

  vpc_security_group_ids = [aws_security_group.shared_ec2.id]
  iam_instance_profile   = aws_iam_instance_profile.shared_ec2.name

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    Name = "${var.project_name}-ec2-01"
  }
}
resource "aws_instance" "workload" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.workload_private.id
  private_ip                  = "10.50.11.10"
  associate_public_ip_address = false

  vpc_security_group_ids = [aws_security_group.workload_ec2.id]
  iam_instance_profile   = aws_iam_instance_profile.workload_ec2.name

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    Name = "${var.project_name}-ec2-02"
  }
}
