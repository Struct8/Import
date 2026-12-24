resource "aws_sns_topic" "order_events" {
  name              = "${local.prefix}-order-events"
  kms_master_key_id = aws_kms_key.orders.arn
  tags = local.tags
}
