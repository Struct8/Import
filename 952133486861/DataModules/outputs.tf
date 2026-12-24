output "bucket_name" {
  value = module.files_bucket.s3_bucket_id
}

output "sessions_table_name" {
  value = module.sessions_table.dynamodb_table_id
}

output "queue_urls" {
  value = { for k, q in module.queue : k => q.queue_url }
}

output "app_data_policy_arn" {
  value = aws_iam_policy.app_data.arn
}
