module "network" {
  source   = "./modules/vpc"
  for_each = var.networks

  name      = "${local.name}-${each.key}"
  cidr      = each.value.cidr
  zones     = local.zones
  tiers     = each.value.tiers
  endpoints = each.value.endpoint
}
