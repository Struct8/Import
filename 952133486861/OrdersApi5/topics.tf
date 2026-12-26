resource "aws_sns_topic" "events" {
  name              = "${local.prefix}-order-events"
  kms_master_key_id = aws_kms_key.orders.arn
  tags              = local.tags
}

moved {
  from = aws_sns_topic.order_events
  to   = aws_sns_topic.events
}

resource "aws_sns_topic" "extra" {
  name = "${local.prefix}-extra"
}
