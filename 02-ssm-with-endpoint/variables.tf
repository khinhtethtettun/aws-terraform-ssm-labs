#############################################################
# General Variables
#############################################################

variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-southeast-1"
}

variable "prefix" {
  description = "Resource naming prefix"
  type        = string
  default     = "cie-lab02"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "lab"
}

#############################################################
# Network Variables
#############################################################

variable "vpc_address_space" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.200.0.0/16"
}

variable "private_subnet_cidr" {
  description = "Private subnet CIDR blocks"
  type        = list(string)
  default     = ["10.200.11.0/24", "10.200.12.0/24"]
}

#############################################################
# EC2 Variables
#############################################################

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "instance_private_ips" {
  description = "Private IP addresses of EC2 instances"
  type        = list(string)
  default     = ["10.200.11.10", "10.200.12.10"]
}