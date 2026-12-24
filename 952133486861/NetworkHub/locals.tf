data "aws_availability_zones" "here" {
  state = "available"
}

locals {
  name  = "s8a7"
  zones = slice(data.aws_availability_zones.here.names, 0, var.zones)
}
