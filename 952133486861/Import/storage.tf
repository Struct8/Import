# Bucket of the function Function3-test, in the account-regional namespace:
# its name ends with the account, the Region and "-an".
resource "aws_s3_bucket" "my-bucket-test" {
  bucket              = "my-bucket-test-${data.aws_caller_identity.current.account_id}-${data.aws_region.current.region}-an"
  bucket_namespace    = "account-regional"
  force_destroy       = false
  object_lock_enabled = false

  tags = {
    Name = "my-bucket-test"
  }
}

resource "aws_s3_bucket_ownership_controls" "my-bucket-test_controls" {
  bucket = aws_s3_bucket.my-bucket-test.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "my-bucket-test_block" {
  bucket = aws_s3_bucket.my-bucket-test.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "my-bucket-test_configuration" {
  bucket = aws_s3_bucket.my-bucket-test.id

  rule {
    bucket_key_enabled = true

    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "my-bucket-test_versioning" {
  bucket = aws_s3_bucket.my-bucket-test.id

  versioning_configuration {
    status     = "Suspended"
    mfa_delete = "Disabled"
  }
}

# Requests over plain HTTP are refused, from any principal.
data "aws_iam_policy_document" "aws_s3_bucket_policy_my-bucket-test_st_Import_doc" {
  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = [aws_s3_bucket.my-bucket-test.arn, "${aws_s3_bucket.my-bucket-test.arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = [false]
    }
  }
}

resource "aws_s3_bucket_policy" "aws_s3_bucket_policy_my-bucket-test_st_Import" {
  bucket = aws_s3_bucket.my-bucket-test.id
  policy = data.aws_iam_policy_document.aws_s3_bucket_policy_my-bucket-test_st_Import_doc.json
}
