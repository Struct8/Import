data "aws_region" "current" {}

resource "aws_vpc" "this" {
  cidr_block           = var.cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = var.name }
}

module "tier" {
  source   = "./modules/tier"
  for_each = var.tiers

  name   = "${var.name}-${each.key}"
  vpc_id = aws_vpc.this.id
  cidr   = cidrsubnet(var.cidr, 4, each.value.index)
  zones  = var.zones
  public = each.value.public
}

locals {
  public = [for key, tier in var.tiers : key if tier.public]
}

resource "aws_internet_gateway" "this" {
  count  = length(local.public) > 0 ? 1 : 0
  vpc_id = aws_vpc.this.id

  tags = { Name = var.name }
}

resource "aws_route" "internet" {
  for_each = toset(local.public)

  route_table_id         = module.tier[each.key].route_table_id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this[0].id
}

resource "aws_vpc_endpoint" "gateway" {
  for_each = toset(var.endpoints)

  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${data.aws_region.current.region}.${each.key}"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [for tier in module.tier : tier.route_table_id]

  tags = { Name = "${var.name}-${each.key}" }
}
