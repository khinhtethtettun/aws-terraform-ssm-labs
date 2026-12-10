# SSM Private Hosted Zone
resource "aws_route53_zone" "ssm" {
  name = "ssm.ap-southeast-1.amazonaws.com"

  vpc {
    vpc_id = aws_vpc.shared.id
  }

  vpc {
    vpc_id = aws_vpc.workload.id
  }

  tags = {
    Name = "${var.project_name}-ssm-phz"
  }
}
resource "aws_route53_record" "ssm" {
  zone_id = aws_route53_zone.ssm.zone_id
  name    = aws_route53_zone.ssm.name
  type    = "A"

  alias {
    name                   = aws_vpc_endpoint.ssm.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.ssm.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}
# SSMMessages Private Hosted Zone
resource "aws_route53_zone" "ssmmessages" {
  name = "ssmmessages.ap-southeast-1.amazonaws.com"

  vpc {
    vpc_id = aws_vpc.shared.id
  }

  vpc {
    vpc_id = aws_vpc.workload.id
  }

  tags = {
    Name = "${var.project_name}-ssmmessages-phz"
  }
}
resource "aws_route53_record" "ssmmessages" {
  zone_id = aws_route53_zone.ssmmessages.zone_id
  name    = aws_route53_zone.ssmmessages.name
  type    = "A"

  alias {
    name                   = aws_vpc_endpoint.ssmmessages.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.ssmmessages.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}
# S3 Private Hosted Zone
resource "aws_route53_zone" "s3" {
  name = "s3.ap-southeast-1.amazonaws.com"

  vpc {
    vpc_id = aws_vpc.shared.id
  }

  vpc {
    vpc_id = aws_vpc.workload.id
  }

  tags = {
    Name = "${var.project_name}-s3-phz"
  }
}
resource "aws_route53_record" "s3" {
  zone_id = aws_route53_zone.s3.zone_id
  name    = aws_route53_zone.s3.name
  type    = "A"

  alias {
    name                   = aws_vpc_endpoint.s3.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.s3.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}
resource "aws_route53_record" "s3_wildcard" {
  zone_id = aws_route53_zone.s3.zone_id
  name    = "*.${aws_route53_zone.s3.name}"
  type    = "A"

  alias {
    name                   = aws_vpc_endpoint.s3.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.s3.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}