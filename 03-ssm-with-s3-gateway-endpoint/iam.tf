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

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.session_manager_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ssm" {
  name = "${var.prefix}-ssm-profile"
  role = aws_iam_role.session_manager_role.name

  tags = {
    Name        = "${var.prefix}-ssm-profile"
    Environment = var.environment
  }
}
resource "aws_iam_policy" "s3_access" {
  name        = "${var.prefix}-s3-policy"
  description = "Allow private EC2 instances to access the lab S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ListLabBucket"
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = aws_s3_bucket.lab.arn
      },
      {
        Sid    = "ReadWriteLabObjects"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = "${aws_s3_bucket.lab.arn}/*"
      }
    ]
  })

  tags = {
    Name        = "${var.prefix}-s3-policy"
    Environment = var.environment
  }
}
resource "aws_iam_role_policy_attachment" "s3_access" {
  role       = aws_iam_role.session_manager_role.name
  policy_arn = aws_iam_policy.s3_access.arn
}