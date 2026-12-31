resource "aws_dynamodb_table" "s8eks-dev-orders" {
  name                        = "${local.name}-orders"
  billing_mode                = "PROVISIONED"
  read_capacity               = 1
  write_capacity              = 1
  table_class                 = "STANDARD"
  deletion_protection_enabled = false

  hash_key = "ID"

  attribute {
    name = "ID"
    type = "S"
  }
}
