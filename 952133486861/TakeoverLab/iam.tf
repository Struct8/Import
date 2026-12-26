data "aws_iam_policy_document" "lambda_function_takeover-lab-worker_st_TakeoverLab_doc" {
  statement {
    sid       = "AllowSQSActions"
    effect    = "Allow"
    actions   = ["sqs:DeleteMessage", "sqs:GetQueueAttributes", "sqs:ReceiveMessage", "sqs:SendMessage"]
    resources = [aws_sqs_queue.shipping.arn]
  }
}

resource "aws_iam_policy" "lambda_function_takeover-lab-worker_st_TakeoverLab" {
  name        = "lambda_function_takeover-lab-worker_st_TakeoverLab"
  description = "Access Policy for takeover-lab-worker"
  policy      = data.aws_iam_policy_document.lambda_function_takeover-lab-worker_st_TakeoverLab_doc.json
}

resource "aws_iam_policy" "takeover-lab-worker" {
  name = "takeover-lab-worker"
  policy = jsonencode({
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": [
        "${aws_cloudwatch_log_group.worker.arn}:*"
      ],
      "Sid": "Logs"
    },
    {
      "Effect": "Allow",
      "Action": [
        "dynamodb:PutItem"
      ],
      "Resource": [
        "${aws_dynamodb_table.takeover-lab-orders.arn}"
      ],
      "Sid": "Orders"
    },
    {
      "Effect": "Allow",
      "Action": [
        "sqs:DeleteMessage",
        "sqs:GetQueueAttributes",
        "sqs:ReceiveMessage"
      ],
      "Resource": [
        "${aws_sqs_queue.queue_orders_this_2.arn}"
      ],
      "Sid": "Queue"
    }
  ]
})
  tags = {
    Project        = "takeover-lab"
    Name           = "takeover-lab-worker"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role" "worker" {
  name                  = "takeover-lab-worker"
  assume_role_policy    = "{\"Statement\":[{\"Action\":\"sts:AssumeRole\",\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"lambda.amazonaws.com\"}}],\"Version\":\"2012-10-17\"}"
  force_detach_policies = false
  max_session_duration  = 3600
  path                  = "/"
  tags = {
    Project        = "takeover-lab"
    Name           = "worker"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role_policy_attachment" "lambda_function_takeover-lab-worker_st_TakeoverLab_attach" {
  policy_arn = aws_iam_policy.lambda_function_takeover-lab-worker_st_TakeoverLab.arn
  role       = aws_iam_role.worker.name
}

resource "aws_iam_role_policy_attachment" "takeover-lab-worker_attach_takeover-lab-worker" {
  policy_arn = aws_iam_policy.takeover-lab-worker.arn
  role       = aws_iam_role.worker.name
}
