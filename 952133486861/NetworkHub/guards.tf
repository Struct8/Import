locals {
  data_rules = [
    { number = 100, port = 5432, cidr = "10.71.0.0/20" },
    { number = 110, port = 6380, cidr = "10.71.0.0/20" },
    { number = 120, port = 5432, cidr = "10.70.16.0/20" },
  ]
}

resource "aws_network_acl" "data" {
  vpc_id     = module.network["orders"].id
  subnet_ids = module.network["orders"].subnets["data"]

  dynamic "ingress" {
    for_each = local.data_rules
    content {
      rule_no    = ingress.value.number
      protocol   = "tcp"
      action     = "allow"
      cidr_block = ingress.value.cidr
      from_port  = ingress.value.port
      to_port    = ingress.value.port
    }
  }

  egress {
    rule_no    = 100
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "10.70.0.0/15"
    from_port  = 1024
    to_port    = 65535
  }

  tags = { Name = "${local.name}-data" }
}

resource "aws_security_group" "tools" {
  name        = "${local.name}-tools"
  description = "The tools in the shared network"
  vpc_id      = module.network["shared"].id

  dynamic "ingress" {
    for_each = { https = 443, ssh = 22 }
    content {
      description = ingress.key
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["10.70.0.0/15"]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
