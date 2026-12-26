resource "aws_sqs_queue" "dlq" {
  for_each = local.queues

  name                      = "${local.prefix}-${each.key}-dlq"
  message_retention_seconds = each.value.dlq_retention
  tags                      = local.tags
}

resource "aws_sqs_queue" "main" {
  for_each = local.queues

  name                       = "${local.prefix}-${each.key}"
  kms_master_key_id          = aws_kms_key.orders.arn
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
  threshold           = 5
  period              = 300
  evaluation_periods  = 1
  dimensions          = { QueueName = aws_sqs_queue.dlq["notifications"].name }
  tags                = local.tags
}

resource "aws_cloudwatch_metric_alarm" "refunds-dlq" {
  alarm_name          = "${local.prefix}-refunds-dlq"
  alarm_description   = "A refund failed three times"
  actions_enabled     = true
  namespace           = "AWS/SQS"
  metric_name         = "ApproximateNumberOfMessagesVisible"
  statistic           = "Maximum"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 0
  period              = 300
  evaluation_periods  = 1
  treat_missing_data  = "missing"
  dimensions          = { QueueName = aws_sqs_queue.dlq["refunds"].name }
  tags                = merge(local.tags, { Name = "refunds-dlq" })
}

resource "aws_sqs_queue" "audit" {
  name                              = "${local.prefix}-audit"
  delay_seconds                     = 0
  fifo_queue                        = false
  kms_data_key_reuse_period_seconds = 300
  max_message_size                  = 262144
  message_retention_seconds         = 1209600
  receive_wait_time_seconds         = 0
  sqs_managed_sse_enabled           = true
  visibility_timeout_seconds        = 30
  tags                              = merge(local.tags, { Name = "audit" })
}

resource "aws_sqs_queue_policy" "audit" {
  queue_url = aws_sqs_queue.audit.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "DenyInsecureTransport"
      Effect    = "Deny"
      Principal = "*"
      Action    = "sqs:*"
      Resource  = aws_sqs_queue.audit.arn
      Condition = { Bool = { "aws:SecureTransport" = "false" } }
    }]
  })
}
