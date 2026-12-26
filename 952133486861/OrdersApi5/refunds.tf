# The refunds queue takes only the refund events of the topic.
resource "aws_sns_topic_subscription" "refunds" {
  topic_arn            = aws_sns_topic.events.arn
  protocol             = "sqs"
  endpoint             = aws_sqs_queue.main["refunds"].arn
  raw_message_delivery = true
  filter_policy        = jsonencode({ type = ["refund"] })
}

resource "aws_sqs_queue_policy" "refunds" {
  queue_url = aws_sqs_queue.main["refunds"].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "FromTopic"
      Effect    = "Allow"
      Principal = { Service = "sns.amazonaws.com" }
      Action    = "sqs:SendMessage"
      Resource  = aws_sqs_queue.main["refunds"].arn
      Condition = { ArnEquals = { "aws:SourceArn" = aws_sns_topic.events.arn } }
    }]
  })
}

resource "aws_lambda_event_source_mapping" "refunds_worker" {
  event_source_arn        = aws_sqs_queue.main["refunds"].arn
  function_name           = aws_lambda_function.this["refund"].arn
  batch_size              = 10
  function_response_types = ["ReportBatchItemFailures"]
}

moved {
  from = aws_lambda_event_source_mapping.refunds
  to   = aws_lambda_event_source_mapping.refunds_worker
}

resource "aws_iam_policy" "refund_access" {
  name = "${local.prefix}-refund-access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ReadQueue"
        Effect   = "Allow"
        Action   = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"]
        Resource = aws_sqs_queue.main["refunds"].arn
      },
      {
        Sid      = "WriteOrder"
        Effect   = "Allow"
        Action   = ["dynamodb:GetItem", "dynamodb:UpdateItem", "dynamodb:DeleteItem"]
        Resource = aws_dynamodb_table.orders.arn
      },
      {
        Sid      = "SendAudit"
        Effect   = "Allow"
        Action   = ["sqs:SendMessage"]
        Resource = aws_sqs_queue.audit.arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "refund_access" {
  role       = aws_iam_role.function["refund"].name
  policy_arn = aws_iam_policy.refund_access.arn
}
