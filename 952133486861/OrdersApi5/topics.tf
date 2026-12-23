resource "aws_sns_topic" "order_events" {
  name = "${local.prefix}-order-events"
  tags = local.tags
}
