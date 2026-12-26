output "log_group_name" {
  description = "Name of the application CloudWatch log group."
  value       = aws_cloudwatch_log_group.app.name
}

output "cpu_alarm_name" {
  description = "Name of the high CPU CloudWatch alarm."
  value       = aws_cloudwatch_metric_alarm.high_cpu.alarm_name
}