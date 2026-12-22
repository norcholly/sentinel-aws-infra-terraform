output "log_group_name" {
  value = aws_cloudwatch_log_group.app.name
}

output "cpu_alarm_name" {
  value = aws_cloudwatch_metric_alarm.high_cpu.alarm_name
}