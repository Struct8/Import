resource "aws_cloudwatch_event_rule" "daily" {
  name                = "${local.prefix}-daily"
  description         = "Every day at 6h UTC"
  schedule_expression = "cron(0 6 * * ? *)"
  tags                = local.tags
}

resource "aws_cloudwatch_event_target" "daily" {
  for_each = local.daily

  rule = aws_cloudwatch_event_rule.daily.name
  arn  = aws_lambda_function.this[each.key].arn
}

resource "aws_lambda_permission" "daily" {
  for_each = local.daily

  statement_id  = "AllowDailyRule"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this[each.key].function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.daily.arn
}

resource "aws_sns_topic" "order_events" {
  name              = "${local.prefix}-order-events"
  kms_master_key_id = aws_kms_key.orders.arn
  tags = local.tags
}
