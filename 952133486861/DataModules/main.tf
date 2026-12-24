data "aws_caller_identity" "current" {}

locals {
  name        = "${var.project_name}-${var.environment}"
  bucket_name = "${local.name}-files-${data.aws_caller_identity.current.account_id}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# Bucket of the application's files, versioned, with old versions expiring.
module "files_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.18.0"

  bucket        = local.bucket_name
  force_destroy = true

  versioning = {
    enabled = true
  }

  lifecycle_rule = [
    {
      id      = "expire-old-versions"
      enabled = true
      filter  = {}

      noncurrent_version_expiration = {
        noncurrent_days = 30
      }
    }
  ]
}

# Table of the application's sessions, billed by request.
module "sessions_table" {
  source  = "terraform-aws-modules/dynamodb-table/aws"
  version = "5.5.0"

  name         = "${local.name}-sessions"
  hash_key     = "session_id"
  billing_mode = "PAY_PER_REQUEST"

  ttl_enabled        = true
  ttl_attribute_name = "expires_at"

  attributes = [
    {
      name = "session_id"
      type = "S"
    }
  ]
}

# A local module, called once per queue with for_each.
module "queue" {
  source   = "./modules/queue-with-dlq"
  for_each = var.queues

  name                       = "${local.name}-${each.key}"
  visibility_timeout_seconds = each.value.visibility_timeout_seconds
  max_receive_count          = each.value.max_receive_count
}

# Access of the application to the bucket, the table and the queues. A
# root-level policy on purpose: it reads outputs of three different modules.
data "aws_iam_policy_document" "app_data" {
  statement {
    sid       = "Files"
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["${module.files_bucket.s3_bucket_arn}/*"]
  }

  statement {
    sid       = "Sessions"
    actions   = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:DeleteItem"]
    resources = [module.sessions_table.dynamodb_table_arn]
  }

  statement {
    sid       = "Queues"
    actions   = ["sqs:SendMessage", "sqs:ReceiveMessage", "sqs:DeleteMessage"]
    resources = [for q in module.queue : q.queue_arn]
  }
}

resource "aws_iam_policy" "app_data" {
  name        = "${local.name}-app-data"
  description = "Access of the application to its bucket, table and queues"
  policy      = data.aws_iam_policy_document.app_data.json
}
