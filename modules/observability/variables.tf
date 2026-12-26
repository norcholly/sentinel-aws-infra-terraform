variable "project_name" {
  description = "Project name, used as a prefix in resource names."
  type        = string
}

variable "environment" {
  description = "Deployment environment (e.g. dev, prod), used in resource names."
  type        = string
}

variable "instance_id" {
  description = "ID of the EC2 instance monitored by the CPU alarm."
  type        = string
}

variable "log_retention_days" {
  description = "Number of days to keep application logs in CloudWatch Logs."
  type        = number
  default     = 7
}

variable "cpu_threshold" {
  description = "Average CPU utilization (%) above which the alarm fires."
  type        = number
  default     = 80
}