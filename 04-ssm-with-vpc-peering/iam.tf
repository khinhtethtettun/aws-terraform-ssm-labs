# Shared EC2 IAM Role
resource "aws_iam_role" "shared_ec2" {
  name = "${var.project_name}-shared-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-shared-ec2-role"
  }
}
# Workload EC2 IAM Role
resource "aws_iam_role" "workload_ec2" {
  name = "${var.project_name}-workload-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-workload-ec2-role"
  }
}
# Shared EC2 SSM Permission
resource "aws_iam_role_policy_attachment" "shared_ec2_ssm" {
  role       = aws_iam_role.shared_ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Workload EC2 SSM Permission
resource "aws_iam_role_policy_attachment" "workload_ec2_ssm" {
  role       = aws_iam_role.workload_ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
# Shared EC2 Instance Profile
resource "aws_iam_instance_profile" "shared_ec2" {
  name = "${var.project_name}-shared-ec2-profile"
  role = aws_iam_role.shared_ec2.name
}

# Workload EC2 Instance Profile
resource "aws_iam_instance_profile" "workload_ec2" {
  name = "${var.project_name}-workload-ec2-profile"
  role = aws_iam_role.workload_ec2.name
}