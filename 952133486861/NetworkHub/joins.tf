# The shared network sees the two others. They do not see each other.
resource "aws_vpc_peering_connection" "shared" {
  for_each = toset(["orders", "reports"])

  vpc_id      = module.network["shared"].id
  peer_vpc_id = module.network[each.key].id
  auto_accept = true

  tags = { Name = "${local.name}-shared-${each.key}" }
}

resource "aws_route" "to_shared" {
  for_each = aws_vpc_peering_connection.shared

  route_table_id            = module.network[each.key].route_tables["app"]
  destination_cidr_block    = module.network["shared"].cidr
  vpc_peering_connection_id = each.value.id
}

resource "aws_route" "from_shared" {
  for_each = aws_vpc_peering_connection.shared

  route_table_id            = module.network["shared"].route_tables["tools"]
  destination_cidr_block    = module.network[each.key].cidr
  vpc_peering_connection_id = each.value.id
}
