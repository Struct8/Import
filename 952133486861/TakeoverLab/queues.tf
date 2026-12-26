# Two queues from the same local module: their addresses carry the module and its key.
module "queue" {
  source   = "./modules/queue"
  for_each = var.queues

  name       = "${local.name}-${each.key}"
  visibility = each.value.visibility
  attempts   = each.value.attempts
}

resource "aws_sns_topic" "events" {
  name = "${local.name}-events"
}

# A resource behind a count: its address has an index.
resource "aws_sns_topic" "audit" {
  count = var.keep_audit_topic ? 1 : 0
  name  = "${local.name}-audit"
}

resource "aws_sns_topic_subscription" "orders" {
  topic_arn            = aws_sns_topic.events.arn
  protocol             = "sqs"
  endpoint             = module.queue["orders"].arn
  raw_message_delivery = true
}

data "aws_iam_policy_document" "orders_queue" {
  statement {
    sid       = "EventsTopic"
    actions   = ["sqs:SendMessage"]
    resources = [module.queue["orders"].arn]

    principals {
      type        = "Service"
      identifiers = ["sns.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_sns_topic.events.arn]
    }
  }
}

resource "aws_sqs_queue_policy" "orders" {
  queue_url = module.queue["orders"].url
  policy    = data.aws_iam_policy_document.orders_queue.json
}
