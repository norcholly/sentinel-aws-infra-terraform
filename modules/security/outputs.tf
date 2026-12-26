output "alb_sg_id" {
  description = "ID of the ALB security group (HTTP from the internet)."
  value       = aws_security_group.alb_sg.id
}

output "app_sg_id" {
  description = "ID of the application security group (app port from the ALB security group only)."
  value       = aws_security_group.app_sg.id
}

output "ssm_instance_profile_name" {
  description = "Name of the EC2 instance profile that allows SSM Session Manager access."
  value       = aws_iam_instance_profile.ssm_profile.name
}
