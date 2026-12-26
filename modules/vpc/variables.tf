variable "project_name" {
  description = "Project name, used as a prefix in resource names."
  type        = string
}

variable "environment" {
  description = "Deployment environment (e.g. dev, prod), used in resource names."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC (e.g. 10.0.0.0/16)."
  type        = string
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets, one per availability zone (in AZ order)."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for the private subnets, one per availability zone (in AZ order)."
  type        = list(string)
}
