resource "aws_s3_bucket" "zone" {
  for_each = local.zones

  bucket        = "${var.name}-${each.key}-${local.account_id}"
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "zone" {
  for_each = local.zones

  bucket                  = aws_s3_bucket.zone[each.key].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "zone" {
  for_each = { for name, zone in local.zones : name => zone if zone.expiration != null }

  bucket = aws_s3_bucket.zone[each.key].id

  rule {
    id     = "expire"
    status = "Enabled"

    filter {}

    expiration {
      days = each.value.expiration
    }
  }
}

resource "aws_s3_object" "job" {
  bucket = aws_s3_bucket.zone["curated"].id
  key    = "jobs/curate.py"
  source = "${path.module}/src/jobs/curate.py"
  etag   = filemd5("${path.module}/src/jobs/curate.py")
}
