variable "region" {
  type    = string
  default = "ap-southeast-1"
}

variable "prefix" {
  type    = string
  default = "cie-lab03"
}

variable "environment" {
  type    = string
  default = "lab"
}

variable "vpc_address_space" {
  type    = string
  default = "10.30.0.0/16"
}

variable "private_subnet_cidr" {
  type    = list(string)
  default = ["10.30.11.0/24", "10.30.12.0/24"]
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "instance_private_ips" {
  type    = list(string)
  default = ["10.30.11.10", "10.30.12.10"]
}