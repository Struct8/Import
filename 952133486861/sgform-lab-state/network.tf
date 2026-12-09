resource "aws_vpc" "vpc-sgform" {
  cidr_block           = "10.90.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  instance_tenancy     = "default"
  tags = {
    Name           = "vpc-sgform"
    State          = "sgform-lab-state"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_vpc_security_group_egress_rule" "rule_grp_a_egress_all_protocols" {
  security_group_id = aws_security_group.grp-a.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "rule_grp_b_egress_all_protocols" {
  security_group_id = aws_security_group.grp-b.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "rule_grp_a_ingress_tcp_443" {
  security_group_id = aws_security_group.grp-a.id
  cidr_ipv4         = "10.1.0.0/16"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}

resource "aws_vpc_security_group_ingress_rule" "rule_grp_b_ingress_tcp_22" {
  security_group_id = aws_security_group.grp-b.id
  cidr_ipv4         = "10.2.0.0/16"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "rule_grp_b_ingress_tcp_22_from_10_3_0_0_16" {
  security_group_id = aws_security_group.grp-b.id
  cidr_ipv4         = "10.3.0.0/16"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "rule_grp_b_to_grp_a_tcp_8080" {
  referenced_security_group_id = aws_security_group.grp-b.id
  security_group_id            = aws_security_group.grp-a.id
  description                  = "Allow from grp-b (tcp:8080-8080)"
  from_port                    = 8080
  ip_protocol                  = "tcp"
  to_port                      = 8080
}

resource "aws_subnet" "snet-sgform-a" {
  vpc_id                  = aws_vpc.vpc-sgform.id
  availability_zone       = "us-west-2a"
  cidr_block              = "10.90.1.0/24"
  map_public_ip_on_launch = false
  tags = {
    Name           = "snet-sgform-a"
    State          = "sgform-lab-state"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_security_group" "grp-a" {
  name                   = "grp-a"
  vpc_id                 = aws_vpc.vpc-sgform.id
  revoke_rules_on_delete = false
  tags = {
    Name           = "grp-a"
    State          = "sgform-lab-state"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_security_group" "grp-b" {
  name                   = "grp-b"
  vpc_id                 = aws_vpc.vpc-sgform.id
  revoke_rules_on_delete = false
  tags = {
    Name           = "grp-b"
    State          = "sgform-lab-state"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_security_group" "instance_ec2-sgform_group" {
  name                   = "instance_ec2-sgform_group"
  vpc_id                 = aws_vpc.vpc-sgform.id
  revoke_rules_on_delete = false
}

resource "aws_security_group_rule" "rule_instance_ec2_sgform_group_egress_all_protocols" {
  security_group_id = aws_security_group.instance_ec2-sgform_group.id
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 0
  protocol          = "-1"
  to_port           = 0
  type              = "egress"
}

resource "aws_security_group_rule" "rule_instance_ec2_sgform_group_ingress_tcp_80" {
  security_group_id = aws_security_group.instance_ec2-sgform_group.id
  cidr_blocks       = ["10.4.0.0/16"]
  from_port         = 80
  protocol          = "tcp"
  to_port           = 80
  type              = "ingress"
}
