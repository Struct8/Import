resource "aws_dynamodb_table" "orders" {
  name                        = "${local.prefix}-orders"
  billing_mode                = "PAY_PER_REQUEST"
  hash_key                    = "order_id"
  deletion_protection_enabled = true

  attribute {
    name = "order_id"
    type = "S"
  }

  ttl {
    attribute_name = "expires_at"
    enabled        = true
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = aws_kms_key.orders.arn
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = local.tags
}

resource "aws_dynamodb_table" "refund-history" {
  name                        = "${local.prefix}-refund-history"
  billing_mode                = "PAY_PER_REQUEST"
  hash_key                    = "refund_id"
  deletion_protection_enabled = false
  table_class                 = "STANDARD"

  attribute {
    name = "refund_id"
    type = "S"
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = { Name = "refund-history" }
}
