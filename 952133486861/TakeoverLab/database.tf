resource "aws_dynamodb_table" "takeover-lab-orders" {
  name         = "takeover-lab-orders"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"
  attribute {
    name = "id"
    type = "S"
  }
  tags = {
    Project        = "takeover-lab"
    Name           = "takeover-lab-orders"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}
