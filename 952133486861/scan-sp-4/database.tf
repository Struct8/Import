resource "aws_dynamodb_table" "DicionarioDB" {
  name                        = "DicionarioDB"
  billing_mode                = "PROVISIONED"
  deletion_protection_enabled = false
  hash_key                    = "Key"
  read_capacity               = 5
  stream_enabled              = true
  stream_view_type            = "KEYS_ONLY"
  table_class                 = "STANDARD"
  write_capacity              = 5
  attribute {
    name = "Key"
    type = "S"
  }
  lifecycle {
    ignore_changes = [read_capacity, write_capacity]
  }
  point_in_time_recovery {
    enabled = false
  }
  tags = {
    Name           = "DicionarioDB"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
  ttl {
    enabled = false
  }
}
