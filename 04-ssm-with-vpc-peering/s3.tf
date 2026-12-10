data "aws_caller_identity" "current" {}
resource "aws_s3_bucket" "lab" {
  bucket        = "${var.project_name}-s3-${data.aws_caller_identity.current.account_id}"
  force_destroy = true

  tags = {
    Name = "${var.project_name}-s3"
  }
}
resource "aws_s3_bucket_public_access_block" "lab" {
  bucket = aws_s3_bucket.lab.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
resource "aws_iam_policy" "s3_access" {
  name        = "${var.project_name}-s3-access-policy"
  description = "Allow EC2 instances to access lab S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = aws_s3_bucket.lab.arn
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = "${aws_s3_bucket.lab.arn}/*"
      }
    ]
  })
}
resource "aws_iam_role_policy_attachment" "shared_ec2_s3" {
  role       = aws_iam_role.shared_ec2.name
  policy_arn = aws_iam_policy.s3_access.arn
}
resource "aws_iam_role_policy_attachment" "workload_ec2_s3" {
  role       = aws_iam_role.workload_ec2.name
  policy_arn = aws_iam_policy.s3_access.arn
}

