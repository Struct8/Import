# The site reads the product images.
data "aws_iam_policy_document" "web_assets" {
  statement {
    sid       = "ReadAssets"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.assets.arn}/*"]
  }
}

resource "aws_iam_role_policy" "web_assets" {
  name   = "read-assets"
  role   = module.service["web"].task_role_name
  policy = data.aws_iam_policy_document.web_assets.json
}

# The worker takes the jobs from the queue.
data "aws_iam_policy_document" "worker_jobs" {
  statement {
    sid       = "TakeJobs"
    actions   = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"]
    resources = [aws_sqs_queue.jobs.arn]
  }
}

resource "aws_iam_role_policy" "worker_jobs" {
  name   = "take-jobs"
  role   = module.service["worker"].task_role_name
  policy = data.aws_iam_policy_document.worker_jobs.json
}
