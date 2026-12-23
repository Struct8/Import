module "archive" {
  source = "./modules/archive"

  prefix             = local.prefix
  tags               = local.tags
  runtime            = var.runtime
  log_retention_days = var.log_retention_days
  table_name         = aws_dynamodb_table.orders.name
  table_arn          = aws_dynamodb_table.orders.arn
  package            = { bucket = aws_s3_bucket.artifacts.bucket, key = aws_s3_object.package["archive"].key }
}

moved {
  from = aws_iam_role.archive
  to   = module.archive.aws_iam_role.archive
}

moved {
  from = aws_iam_policy.archive_table
  to   = module.archive.aws_iam_policy.archive_table
}

moved {
  from = aws_iam_role_policy_attachment.archive_table
  to   = module.archive.aws_iam_role_policy_attachment.archive_table
}

moved {
  from = aws_cloudwatch_log_group.archive
  to   = module.archive.aws_cloudwatch_log_group.archive
}

moved {
  from = aws_iam_policy.archive_logs
  to   = module.archive.aws_iam_policy.archive_logs
}

moved {
  from = aws_iam_role_policy_attachment.archive_logs
  to   = module.archive.aws_iam_role_policy_attachment.archive_logs
}

moved {
  from = aws_lambda_function.archive
  to   = module.archive.aws_lambda_function.archive
}
