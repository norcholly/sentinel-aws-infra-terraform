output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "alb_sg_id" {
  value = module.security.alb_sg_id
}

output "app_sg_id" {
  value = module.security.app_sg_id
}

output "ssm_instance_profile_name" {
  value = module.security.ssm_instance_profile_name
}

output "instance_id" {
  value = module.compute.instance_id
}

output "alb_dns_name" {
  value = module.compute.alb_dns_name
}

output "log_group_name" {
  value = module.observability.log_group_name
}

output "cpu_alarm_name" {
  value = module.observability.cpu_alarm_name
}
