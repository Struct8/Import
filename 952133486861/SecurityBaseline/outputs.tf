output "alerts_topic" {
  description = "Topic every alert goes to."
  value       = aws_sns_topic.security.arn
}

output "alarms" {
  value = concat([for alarm in aws_cloudwatch_metric_alarm.watched : alarm.alarm_name], [aws_cloudwatch_metric_alarm.findings_waiting.alarm_name])
}
