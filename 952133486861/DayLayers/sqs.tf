# Creating SQS queue for the jobs of the application tier
resource "aws_sqs_queue" "app-jobs" {
  name                              = "app-jobs"
  fifo_queue                        = false
  delay_seconds                     = 0
  max_message_size                  = 262144
  message_retention_seconds         = 345600
  receive_wait_time_seconds         = 0
  visibility_timeout_seconds        = 60
  sqs_managed_sse_enabled           = true
  kms_data_key_reuse_period_seconds = 300

  tags = {
    Name = "app-jobs"
  }
}

# Queue policy: only HTTPS
data "aws_iam_policy_document" "app-jobs" {
  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    actions   = ["sqs:*"]
    resources = [aws_sqs_queue.app-jobs.arn]
    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_sqs_queue_policy" "app-jobs" {
  queue_url = aws_sqs_queue.app-jobs.id
  policy    = data.aws_iam_policy_document.app-jobs.json
}
