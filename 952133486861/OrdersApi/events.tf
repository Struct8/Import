resource "aws_cloudwatch_event_rule" "every_day" {
  name                = "${local.prefix}-daily"
  description         = "Every day at 6h UTC"
  schedule_expression = "cron(0 6 * * ? *)"
  tags                = local.tags
}

resource "aws_cloudwatch_event_target" "daily" {
  for_each = local.daily

  rule = aws_cloudwatch_event_rule.every_day.name
  arn  = aws_lambda_function.this[each.key].arn
}

resource "aws_lambda_permission" "daily" {
  for_each = local.daily

  statement_id  = "AllowDailyRule"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this[each.key].function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.every_day.arn
}

moved {
  from = aws_cloudwatch_event_rule.daily
  to   = aws_cloudwatch_event_rule.every_day
}
