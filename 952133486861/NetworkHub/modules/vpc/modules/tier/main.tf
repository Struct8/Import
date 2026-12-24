variable "name" { type = string }
variable "vpc_id" { type = string }
variable "cidr" { type = string }
variable "zones" { type = list(string) }
variable "public" { type = bool }

resource "aws_subnet" "this" {
  for_each = { for index, zone in var.zones : zone => index }

  vpc_id                  = var.vpc_id
  availability_zone       = each.key
  cidr_block              = cidrsubnet(var.cidr, 4, each.value)
  map_public_ip_on_launch = var.public

  tags = { Name = "${var.name}-${each.value}" }
}

resource "aws_route_table" "this" {
  vpc_id = var.vpc_id

  tags = { Name = var.name }
}

resource "aws_route_table_association" "this" {
  for_each = aws_subnet.this

  subnet_id      = each.value.id
  route_table_id = aws_route_table.this.id
}

output "subnet_ids" { value = [for subnet in aws_subnet.this : subnet.id] }
output "route_table_id" { value = aws_route_table.this.id }

moved {
  from = aws_subnet.this[0]
  to   = aws_subnet.this["us-west-2a"]
}

moved {
  from = aws_route_table_association.this[0]
  to   = aws_route_table_association.this["us-west-2a"]
}

moved {
  from = aws_subnet.this[1]
  to   = aws_subnet.this["us-west-2b"]
}

moved {
  from = aws_route_table_association.this[1]
  to   = aws_route_table_association.this["us-west-2b"]
}
