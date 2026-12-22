resource "aws_sqs_queue" "dlq" {
  for_each = local.queues

  name                      = "${local.prefix}-${each.key}-dlq"
  message_retention_seconds = 1209600
  tags                      = local.tags
}

resource "aws_sqs_queue" "main" {
  for_each = local.queues

  name                       = "${local.prefix}-${each.key}"
  visibility_timeout_seconds = each.value.visibility_timeout
  tags                       = local.tags

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[each.key].arn
    maxReceiveCount     = each.value.max_receive_count
  })
}

resource "aws_lambda_event_source_mapping" "notifications" {
  event_source_arn = aws_sqs_queue.main["notifications"].arn
  function_name    = aws_lambda_function.this["notify"].arn
  batch_size       = 10
}

resource "aws_cloudwatch_metric_alarm" "dlq" {
  count = var.alarms_enabled ? 1 : 0

  alarm_name          = "${local.prefix}-notifications-dlq"
  alarm_description   = "A notification failed five times"
  namespace           = "AWS/SQS"
  metric_name         = "ApproximateNumberOfMessagesVisible"
  statistic           = "Maximum"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 0
  period              = 300
  evaluation_periods  = 1
  dimensions          = { QueueName = aws_sqs_queue.dlq["notifications"].name }
  tags                = local.tags
}

# Copies of the orders, kept for two days.
resource "aws_sqs_queue" "s8a1-dev-audit" {
  name                      = "${local.prefix}-audit"
  message_retention_seconds = 172800
  sqs_managed_sse_enabled   = true
  tags                      = merge(local.tags, { Name = "s8a1-dev-audit" })
}
