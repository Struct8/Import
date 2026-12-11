resource "aws_dynamodb_table" "rename-test-three" {
  name                        = "rename-test-three"
  billing_mode                = "PROVISIONED"
  deletion_protection_enabled = false
  hash_key                    = "id"
  read_capacity               = 1
  stream_enabled              = false
  table_class                 = "STANDARD"
  write_capacity              = 1
  attribute {
    name = "id"
    type = "S"
  }
  tags = {
    Name           = "rename-test-three"
    State          = "boundary-lab"
    Struct8Creator = "Contato Struct"
  }
}
