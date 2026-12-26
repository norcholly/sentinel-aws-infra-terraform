output "instance_id" {
  description = "ID of the application EC2 instance."
  value       = aws_instance.app.id
}

output "alb_dns_name" {
  description = "Public DNS name of the ALB (entry point for HTTP traffic)."
  value       = aws_lb.app.dns_name
}

output "target_group_arn" {
  description = "ARN of the ALB target group."
  value       = aws_lb_target_group.app.arn
}