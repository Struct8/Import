resource "aws_s3_bucket" "dicionario-consterapia-dev" {
  bucket              = "dicionario-consterapia-dev"
  force_destroy       = false
  object_lock_enabled = false
  tags = {
    Name           = "dicionario-consterapia-dev"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_s3_bucket_abac" "dicionario-consterapia-dev_abac" {
  bucket = aws_s3_bucket.dicionario-consterapia-dev.id
  abac_status {
    status = "Disabled"
  }
}

resource "aws_s3_bucket_ownership_controls" "dicionario-consterapia-dev_controls" {
  bucket = aws_s3_bucket.dicionario-consterapia-dev.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "dicionario-consterapia-dev_block" {
  block_public_acls       = true
  block_public_policy     = true
  bucket                  = aws_s3_bucket.dicionario-consterapia-dev.id
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "dicionario-consterapia-dev_configuration" {
  bucket = aws_s3_bucket.dicionario-consterapia-dev.id
  rule {
    blocked_encryption_types = ["SSE-C"]
    bucket_key_enabled       = true
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "dicionario-consterapia-dev_versioning" {
  bucket = aws_s3_bucket.dicionario-consterapia-dev.id
  versioning_configuration {
    mfa_delete = "Disabled"
    status     = "Disabled"
  }
}
