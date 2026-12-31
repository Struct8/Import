#####
# Telemetry bucket
#####
resource "aws_s3_bucket" "eks-us-dev-telemetry-952133486861" {
  # Names in the account-regional namespace must end with "-<account id>-<region>-an".
  bucket           = "${var.name_prefix}-telemetry-952133486861-${data.aws_caller_identity.current.account_id}-${data.aws_region.current.name}-an"
  bucket_namespace = "account-regional"

  force_destroy       = false
  object_lock_enabled = false
}

resource "aws_s3_bucket_versioning" "eks-us-dev-telemetry-952133486861" {
  bucket = aws_s3_bucket.eks-us-dev-telemetry-952133486861.id

  versioning_configuration {
    status     = "Suspended"
    mfa_delete = "Disabled"
  }
}

resource "aws_s3_bucket_public_access_block" "eks-us-dev-telemetry-952133486861" {
  bucket = aws_s3_bucket.eks-us-dev-telemetry-952133486861.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "eks-us-dev-telemetry-952133486861" {
  bucket = aws_s3_bucket.eks-us-dev-telemetry-952133486861.id

  rule {
    bucket_key_enabled = true

    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_ownership_controls" "eks-us-dev-telemetry-952133486861" {
  bucket = aws_s3_bucket.eks-us-dev-telemetry-952133486861.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_policy" "eks-us-dev-telemetry-952133486861" {
  bucket = aws_s3_bucket.eks-us-dev-telemetry-952133486861.id
  policy = data.aws_iam_policy_document.telemetry_bucket.json
}
