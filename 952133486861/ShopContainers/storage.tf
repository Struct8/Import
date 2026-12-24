resource "aws_s3_bucket" "assets" {
  bucket        = "${var.name}-shop-assets-952133486861"
  force_destroy = true
}

resource "aws_sqs_queue" "jobs" {
  name                       = "${var.name}-jobs"
  visibility_timeout_seconds = 120
}
