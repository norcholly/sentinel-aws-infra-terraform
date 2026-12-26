variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Project name, used as a prefix in resource names and as the Project tag."
  type        = string
}

variable "environment" {
  description = "Deployment environment name, used in resource names and as the Environment tag."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets, one per availability zone."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for the private subnets, one per availability zone."
  type        = list(string)
}

variable "app_port" {
  description = "TCP port the application listens on behind the ALB."
  type        = number
  default     = 8000
}
