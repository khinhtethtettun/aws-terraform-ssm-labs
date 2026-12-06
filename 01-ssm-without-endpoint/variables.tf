
#############################################################
# AWS Region
#############################################################

variable "region" {
  description = "The region where the resources are created."
  type        = string
  default     = "ap-southeast-1"
}

#############################################################
# VPC Variables
#############################################################

variable "vpc_address_space" {
  description = "The CIDR block for the VPC."
  type        = string
  default     = "10.100.0.0/16"
}

variable "prefix" {
  description = "The prefix for the lab resources."
  type        = string
  default     = "cie-lab01"
}

variable "environment" {
  description = "The environment for the lab resources."
  type        = string
  default     = "lab"
}

#############################################################
# Subnet Variables
#############################################################

variable "public_subnet_cidr" {
  description = "The CIDR blocks for the public subnets."
  type        = list(string)
  default     = ["10.100.1.0/24", "10.100.2.0/24"]
}

variable "private_subnet_cidr" {
  description = "The CIDR blocks for the private subnets."
  type        = list(string)
  default     = ["10.100.11.0/24", "10.100.12.0/24"]
}

#############################################################
# EC2 Variables
#############################################################

variable "instance_type" {
  description = "Specifies the AWS instance type."
  type        = string
  default     = "t3.micro"
}

variable "instance_private_ips" {
  description = "Private IP addresses for the EC2 instances."
  type        = list(string)
  default     = ["10.100.11.10", "10.100.12.10"]
}
