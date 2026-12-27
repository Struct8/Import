output "events_topic" {
  value = aws_sns_topic.events.arn
}

output "queues" {
  value = { for name, queue in module.queue : name => queue.url }
}
