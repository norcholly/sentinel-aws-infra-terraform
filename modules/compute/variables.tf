variable "project_name" {
  description = "Project name, used as a prefix in resource names."
  type        = string
}

variable "environment" {
  description = "Deployment environment (e.g. dev, prod), used in resource names."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC for the ALB target group."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs: the ALB spans all of them, the instance runs in the first one."
  type        = list(string)
}

variable "alb_sg_id" {
  description = "Security group ID attached to the ALB."
  type        = string
}

variable "app_sg_id" {
  description = "Security group ID attached to the application instance."
  type        = string
}

variable "ssm_instance_profile_name" {
  description = "Instance profile name that grants the instance SSM Session Manager access."
  type        = string
}

variable "app_port" {
  description = "TCP port the application listens on (target group and health check port)."
  type        = number
  default     = 8000
}

variable "instance_type" {
  description = "EC2 instance type for the application server."
  type        = string
  default     = "t3.micro"
}