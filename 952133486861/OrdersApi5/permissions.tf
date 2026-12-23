resource "aws_iam_policy" "orders_notifications" {
  name = "${local.prefix}-orders-notifications"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "SendNotifications"
      Effect   = "Allow"
      Action   = ["sqs:SendMessage"]
      Resource = aws_sqs_queue.main["notifications"].arn
    }]
  })
}

resource "aws_iam_role_policy_attachment" "orders_notifications" {
  role       = aws_iam_role.function["orders"].name
  policy_arn = aws_iam_policy.orders_notifications.arn
}

resource "aws_iam_policy" "notify_notifications" {
  name = "${local.prefix}-notify-notifications"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "ReadNotifications"
      Effect   = "Allow"
      Action   = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"]
      Resource = aws_sqs_queue.main["notifications"].arn
    }]
  })
}

resource "aws_iam_role_policy_attachment" "notify_notifications" {
  role       = aws_iam_role.function["notify"].name
  policy_arn = aws_iam_policy.notify_notifications.arn
}

resource "aws_iam_policy" "report_table" {
  name = "${local.prefix}-report-orders"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "ReadOrders"
      Effect   = "Allow"
      Action   = ["dynamodb:GetItem", "dynamodb:Query"]
      Resource = aws_dynamodb_table.orders.arn
    }]
  })
}

resource "aws_iam_role_policy_attachment" "report_table" {
  role       = aws_iam_role.function["report"].name
  policy_arn = aws_iam_policy.report_table.arn
}

resource "aws_iam_policy" "orders_events" {
  name = "${local.prefix}-orders-events"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "PublishEvents"
      Effect   = "Allow"
      Action   = ["sns:Publish"]
      Resource = aws_sns_topic.order_events.arn
    }]
  })
}

resource "aws_iam_role_policy_attachment" "orders_events" {
  role       = aws_iam_role.function["orders"].name
  policy_arn = aws_iam_policy.orders_events.arn
}
