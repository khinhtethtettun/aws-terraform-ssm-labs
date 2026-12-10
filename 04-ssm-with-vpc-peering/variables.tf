variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "cie-lab04"
}

variable "shared_vpc_cidr" {
  description = "CIDR block for Shared Services VPC"
  type        = string
  default     = "10.40.0.0/16"
}

variable "workload_vpc_cidr" {
  description = "CIDR block for Workload VPC"
  type        = string
  default     = "10.50.0.0/16"
}

variable "shared_subnet_cidr" {
  description = "Private subnet CIDR in Shared Services VPC"
  type        = string
  default     = "10.40.11.0/24"
}

variable "workload_subnet_cidr" {
  description = "Private subnet CIDR in Workload VPC"
  type        = string
  default     = "10.50.11.0/24"
}

variable "availability_zone" {
  description = "Availability Zone for private subnets"
  type        = string
  default     = "ap-southeast-1a"
}
