#############################################################
# Private EC2 Instance 01
#############################################################

resource "aws_instance" "private01" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private01.id
  private_ip                  = var.instance_private_ips[0]
  associate_public_ip_address = false

  vpc_security_group_ids = [
    aws_security_group.ssm.id
  ]

  iam_instance_profile = aws_iam_instance_profile.ssm.name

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
    Name        = "${var.prefix}-ec2-01"
    Environment = var.environment
  }
}

#############################################################
# Private EC2 Instance 02
#############################################################

resource "aws_instance" "private02" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private02.id
  private_ip                  = var.instance_private_ips[1]
  associate_public_ip_address = false

  vpc_security_group_ids = [
    aws_security_group.ssm.id
  ]

  iam_instance_profile = aws_iam_instance_profile.ssm.name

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
    Name        = "${var.prefix}-ec2-02"
    Environment = var.environment
  }
}