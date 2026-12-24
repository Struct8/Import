resource "aws_sns_topic" "security" {
  name              = "${local.name}-security"
  kms_master_key_id = aws_kms_key.security.id
}

data "aws_iam_policy_document" "topic" {
  statement {
    sid       = "ServicesPublish"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.security.arn]

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com", "cloudwatch.amazonaws.com", "backup.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }
  }
}

resource "aws_sns_topic_policy" "security" {
  arn    = aws_sns_topic.security.arn
  policy = data.aws_iam_policy_document.topic.json
}

resource "aws_sqs_queue" "findings_dlq" {
  name                    = "${local.name}-findings-dlq"
  sqs_managed_sse_enabled = true
}

resource "aws_sqs_queue" "findings" {
  name                              = "${local.name}-findings"
  message_retention_seconds         = 1209600
  visibility_timeout_seconds        = 120
  kms_master_key_id                 = aws_kms_key.security.id
  kms_data_key_reuse_period_seconds = 300

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.findings_dlq.arn
    maxReceiveCount     = 5
  })

  lifecycle {
    ignore_changes = [visibility_timeout_seconds]
  }
}

data "aws_iam_policy_document" "queue" {
  statement {
    sid       = "TopicSends"
    actions   = ["sqs:SendMessage", "sqs:GetQueueAttributes"]
    resources = [aws_sqs_queue.findings.arn]

    principals {
      type        = "Service"
      identifiers = ["sns.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_sns_topic.security.arn]
    }
  }
}

resource "aws_sqs_queue_policy" "findings" {
  queue_url = aws_sqs_queue.findings.id
  policy    = data.aws_iam_policy_document.queue.json
}

resource "aws_sns_topic_subscription" "findings" {
  topic_arn            = aws_sns_topic.security.arn
  protocol             = "sqs"
  endpoint             = aws_sqs_queue.findings.arn
  raw_message_delivery = true
}
