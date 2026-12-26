output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = module.vpc.public_subnet_ids
}

output "alb_sg_id" {
  description = "ID of the ALB security group."
  value       = module.security.alb_sg_id
}

output "app_sg_id" {
  description = "ID of the application security group."
  value       = module.security.app_sg_id
}

output "ssm_instance_profile_name" {
  description = "Name of the SSM instance profile attached to the app instance."
  value       = module.security.ssm_instance_profile_name
}

output "instance_id" {
  description = "ID of the application EC2 instance (use with: aws ssm start-session --target)."
  value       = module.compute.instance_id
}

output "alb_dns_name" {
  description = "Public DNS name of the ALB; open http://<alb_dns_name>/health to test."
  value       = module.compute.alb_dns_name
}

output "log_group_name" {
  description = "Name of the application CloudWatch log group."
  value       = module.observability.log_group_name
}

output "cpu_alarm_name" {
  description = "Name of the high CPU CloudWatch alarm."
  value       = module.observability.cpu_alarm_name
}
