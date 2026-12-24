data "aws_caller_identity" "current" {}

locals {
  name = "s8a5"
  buckets = {
    site   = "${local.name}-site-${data.aws_caller_identity.current.account_id}"
    logs   = "${local.name}-logs-${data.aws_caller_identity.current.account_id}"
    images = "${local.name}-images-${data.aws_caller_identity.current.account_id}"
  }
  pages = {
    "index.html" = "text/html"
    "404.html"   = "text/html"
    "app.css"    = "text/css"
  }
}

resource "aws_s3_bucket" "this" {
  for_each = local.buckets

  bucket        = each.value
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "this" {
  for_each = aws_s3_bucket.this

  bucket                  = each.value.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "logs" {
  bucket = aws_s3_bucket.this["logs"].id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_object" "page" {
  for_each = local.pages

  bucket       = aws_s3_bucket.this["site"].id
  key          = each.key
  source       = "${path.module}/site/${each.key}"
  content_type = each.value
  etag         = filemd5("${path.module}/site/${each.key}")
}

data "aws_iam_policy_document" "site" {
  statement {
    sid       = "OnlyTheDistributionReads"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.this["site"].arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.site.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "site" {
  bucket = aws_s3_bucket.this["site"].id
  policy = data.aws_iam_policy_document.site.json
}
