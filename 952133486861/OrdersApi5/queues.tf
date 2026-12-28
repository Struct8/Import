resource "aws_sqs_queue" "dlq" {
  for_each = local.queues

  name                      = "${local.prefix}-${each.key}-dlq"
  message_retention_seconds = 1209600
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
