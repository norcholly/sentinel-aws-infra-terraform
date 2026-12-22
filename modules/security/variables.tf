variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "app_port" {
  type    = number
  default = "8000"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}
