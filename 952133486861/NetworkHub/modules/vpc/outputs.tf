output "id" { value = aws_vpc.this.id }
output "cidr" { value = aws_vpc.this.cidr_block }
output "route_tables" { value = { for key, tier in module.tier : key => tier.route_table_id } }
output "subnets" { value = { for key, tier in module.tier : key => tier.subnet_ids } }
