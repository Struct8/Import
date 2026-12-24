output "stream" {
  description = "Stream the applications write to."
  value       = aws_kinesis_stream.events.name
}

output "lake" {
  value = { for name, bucket in aws_s3_bucket.zone : name => bucket.bucket }
}
