data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id

  # One bucket per zone of the lake.
  zones = {
    raw     = { expiration = var.raw_retention_days }
    curated = { expiration = null }
    results = { expiration = 7 }
    audit   = { expiration = 90 }
  }

  event_columns = {
    event_id   = "string"
    type       = "string"
    amount     = "double"
    created_at = "string"
  }
}
