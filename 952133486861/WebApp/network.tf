data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  zones = slice(data.aws_availability_zones.available.names, 0, 2)
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = var.project
  cidr = "10.90.0.0/16"
  azs  = local.zones

  public_subnets      = [for i, _ in local.zones : cidrsubnet("10.90.0.0/16", 8, i)]
  private_subnets     = [for i, _ in local.zones : cidrsubnet("10.90.0.0/16", 8, i + 10)]
  database_subnets    = [for i, _ in local.zones : cidrsubnet("10.90.0.0/16", 8, i + 20)]
  elasticache_subnets = [for i, _ in local.zones : cidrsubnet("10.90.0.0/16", 8, i + 30)]

  enable_nat_gateway = true
  single_nat_gateway = true
}
