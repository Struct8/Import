resource "aws_vpc" "ec2-connect-vpc" {
  cidr_block           = "10.77.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  instance_tenancy     = "default"
  tags = {
    Name           = "ec2-connect-vpc"
    State          = "ec2-connect-lab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_subnet" "ec2-connect-public" {
  vpc_id                  = aws_vpc.ec2-connect-vpc.id
  availability_zone       = "us-east-1a"
  cidr_block              = "10.77.1.0/24"
  map_public_ip_on_launch = true
  tags = {
    Name           = "ec2-connect-public"
    State          = "ec2-connect-lab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_internet_gateway" "ec2-connect-igw" {
  vpc_id = aws_vpc.ec2-connect-vpc.id
  tags = {
    Name           = "ec2-connect-igw"
    State          = "ec2-connect-lab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_route" "route_ec2-connect-rt_to_ec2-connect-igw_ipv4" {
  gateway_id             = aws_internet_gateway.ec2-connect-igw.id
  route_table_id         = aws_route_table.ec2-connect-rt.id
  destination_cidr_block = "0.0.0.0/0"
}

resource "aws_route_table" "ec2-connect-rt" {
  vpc_id = aws_vpc.ec2-connect-vpc.id
  tags = {
    Name           = "ec2-connect-rt"
    State          = "ec2-connect-lab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_route_table_association" "aws_route_table_association_ec2_connect_public_ec2_connect_rt" {
  route_table_id = aws_route_table.ec2-connect-rt.id
  subnet_id      = aws_subnet.ec2-connect-public.id
}

resource "aws_security_group" "instance_ec2-connect-server_group" {
  name   = "instance_ec2-connect-server_group"
  vpc_id = aws_vpc.ec2-connect-vpc.id
}

resource "aws_security_group_rule" "rule_instance_ec2_connect_server_group_egress_all_protocols" {
  security_group_id = aws_security_group.instance_ec2-connect-server_group.id
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 0
  protocol          = "-1"
  to_port           = 0
  type              = "egress"
}

resource "aws_security_group_rule" "rule_instance_ec2_connect_server_group_ingress_tcp_22" {
  security_group_id = aws_security_group.instance_ec2-connect-server_group.id
  cidr_blocks       = ["18.206.107.24/29"]
  description       = "SSH from EC2 Instance Connect in us-east-1"
  from_port         = 22
  protocol          = "tcp"
  to_port           = 22
  type              = "ingress"
}
