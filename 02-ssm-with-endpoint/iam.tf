#############################################################
# IAM Role for Session Manager
#############################################################

resource "aws_iam_role" "session_manager_role" {
  name = "${var.prefix}-ssm-role"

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
    Name        = "${var.prefix}-ssm-role"
    Environment = var.environment
  }
}

#############################################################
# SSM Managed Policy Attachment
#############################################################

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.session_manager_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

#############################################################
# IAM Instance Profile
#############################################################

resource "aws_iam_instance_profile" "ssm" {
  name = "${var.prefix}-ssm-profile"
  role = aws_iam_role.session_manager_role.name

  tags = {
    Name        = "${var.prefix}-ssm-profile"
    Environment = var.environment
  }
}