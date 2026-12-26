resource "aws_vpc" "main_2" {
  cidr_block         = "10.77.0.0/24"
  enable_dns_support = true
  instance_tenancy   = "default"
  tags = {
    Name           = "takeover-lab"
    Project        = "takeover-lab"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_security_group" "takeover-lab-clients" {
  name                   = "takeover-lab-clients"
  vpc_id                 = aws_vpc.main_2.id
  description            = "HTTPS from the network of the lab"
  revoke_rules_on_delete = false
  tags = {
    Project        = "takeover-lab"
    Name           = "takeover-lab-clients"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_security_group_rule" "rule_takeover_lab_clients_egress_all_protocols" {
  security_group_id = aws_security_group.takeover-lab-clients.id
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 0
  protocol          = "-1"
  to_port           = 0
  type              = "egress"
}

resource "aws_security_group_rule" "rule_takeover_lab_clients_ingress_tcp_443" {
  security_group_id = aws_security_group.takeover-lab-clients.id
  cidr_blocks       = ["10.77.0.0/24"]
  description       = "HTTPS"
  from_port         = 443
  protocol          = "tcp"
  to_port           = 443
  type              = "ingress"
}
