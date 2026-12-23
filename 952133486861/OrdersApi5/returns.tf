# Orders the customers send back.
resource "aws_sqs_queue" "returns" {
  name                       = "${local.prefix}-returns"
  visibility_timeout_seconds = 60
  tags                       = local.tags
}
