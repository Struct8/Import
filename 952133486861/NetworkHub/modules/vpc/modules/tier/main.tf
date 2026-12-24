variable "name" { type = string }
variable "vpc_id" { type = string }
variable "cidr" { type = string }
variable "zones" { type = list(string) }
variable "public" { type = bool }

resource "aws_subnet" "this" {
  count = length(var.zones)

  vpc_id                  = var.vpc_id
  availability_zone       = var.zones[count.index]
  cidr_block              = cidrsubnet(var.cidr, 4, count.index)
  map_public_ip_on_launch = var.public

  tags = { Name = "${var.name}-${count.index}" }
}

resource "aws_route_table" "this" {
  vpc_id = var.vpc_id

  tags = { Name = var.name }
}

resource "aws_route_table_association" "this" {
  count = length(var.zones)

  subnet_id      = aws_subnet.this[count.index].id
  route_table_id = aws_route_table.this.id
}

output "subnet_ids" { value = aws_subnet.this[*].id }
output "route_table_id" { value = aws_route_table.this.id }
