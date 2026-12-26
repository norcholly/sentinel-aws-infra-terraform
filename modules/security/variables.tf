variable "project_name" {
  description = "Project name, used as a prefix in resource names."
  type        = string
}

variable "environment" {
  description = "Deployment environment (e.g. dev, prod), used in resource names."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC the security groups are created in."
  type        = string
}

variable "app_port" {
  description = "TCP port the application listens on behind the ALB."
  type        = number
  default     = 8000
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC; the ALB may only reach the app port inside this range."
  type        = string
}
