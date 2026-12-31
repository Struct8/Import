# 3 Attach Role with created policy
# Policy content file in iam-policy.json file

resource "aws_iam_role_policy" "iam-policy" {
  name   = "SSM-S3-Policy-Permission"
  role   = aws_iam_role.iam-role.id
  policy = file("${path.module}/iam-policy.json")
}

# Permission for the application tier to send messages to the app-jobs queue
data "aws_iam_policy_document" "app-jobs-send" {
  statement {
    sid       = "SendJobs"
    effect    = "Allow"
    actions   = ["sqs:SendMessage", "sqs:GetQueueAttributes"]
    resources = [aws_sqs_queue.app-jobs.arn]
  }
}

resource "aws_iam_role_policy" "app-jobs-send" {
  name   = "SQS-Policy-Permission"
  role   = aws_iam_role.iam-role.id
  policy = data.aws_iam_policy_document.app-jobs-send.json
}
