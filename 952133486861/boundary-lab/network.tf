resource "aws_vpc" "boundary-lab-vpc" {
  cidr_block           = "10.77.0.0/24"
  enable_dns_hostnames = true
  enable_dns_support   = true
  instance_tenancy     = "default"
  tags = {
    Name           = "boundary-lab-vpc"
    State          = "boundary-lab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_vpc_security_group_egress_rule" "rule_autoscaling_group_boundary_lab_asg_group_egress_all_protocols" {
  security_group_id = aws_security_group.autoscaling_group_boundary-lab-asg_group.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_subnet" "boundary-lab-subnet" {
  vpc_id                  = aws_vpc.boundary-lab-vpc.id
  availability_zone       = "us-east-1a"
  cidr_block              = "10.77.0.0/26"
  map_public_ip_on_launch = false
  tags = {
    Name           = "boundary-lab-subnet"
    State          = "boundary-lab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_security_group" "autoscaling_group_boundary-lab-asg_group" {
  name                   = "autoscaling_group_boundary-lab-asg_group"
  vpc_id                 = aws_vpc.boundary-lab-vpc.id
  revoke_rules_on_delete = false
  tags = {
    Name           = "autoscaling_group_boundary-lab-asg_group"
    State          = "boundary-lab"
    Struct8Creator = "Contato Struct"
  }
}
