# 5 Creating Security Group for Web Instances Tier With your IP(test purpose) and only access to Web-Tier ALB
resource "aws_security_group" "Web-SG" {
  vpc_id      = aws_vpc.vpc.id
  description = "Protocol Type HTTP"

  tags = {
    Name = "Web-SG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "Web-SG_my-ip" {
  security_group_id = aws_security_group.Web-SG.id
  cidr_ipv4         = "115.110.237.74/32"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "Web-SG_from-web-elb-sg" {
  security_group_id            = aws_security_group.Web-SG.id
  referenced_security_group_id = aws_security_group.web-elb-sg.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "Web-SG_all-ipv4" {
  security_group_id = aws_security_group.Web-SG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "Web-SG_all-ipv6" {
  security_group_id = aws_security_group.Web-SG.id
  cidr_ipv6         = "::/0"
  ip_protocol       = "-1"
}

# Creating Security Group for App Instances Tier With your IP(test purpose) and only access to App-Tier ALB
resource "aws_security_group" "App-SG" {
  vpc_id      = aws_vpc.vpc.id
  description = "Protocol Type HTTP"

  tags = {
    Name = "App-SG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "App-SG_from-app-elb-sg" {
  security_group_id            = aws_security_group.App-SG.id
  referenced_security_group_id = aws_security_group.app-elb-sg.id
  from_port                    = 4000
  to_port                      = 4000
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "App-SG_my-ip" {
  security_group_id = aws_security_group.App-SG.id
  cidr_ipv4         = "115.110.237.74/32"
  from_port         = 4000
  to_port           = 4000
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "App-SG_all-ipv4" {
  security_group_id = aws_security_group.App-SG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "App-SG_all-ipv6" {
  security_group_id = aws_security_group.App-SG.id
  cidr_ipv6         = "::/0"
  ip_protocol       = "-1"
}
# Creating Security Group for RDS Instances Tier With  only access to App-Tier ALB
resource "aws_security_group" "Database-SG" {
  vpc_id      = aws_vpc.vpc.id
  description = "Protocol Type MySQL/Aurora"

  tags = {
    Name = "Database-SG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "Database-SG_from-App-SG" {
  security_group_id            = aws_security_group.Database-SG.id
  referenced_security_group_id = aws_security_group.App-SG.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "Database-SG_all-ipv4" {
  security_group_id = aws_security_group.Database-SG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "Database-SG_all-ipv6" {
  security_group_id = aws_security_group.Database-SG.id
  cidr_ipv6         = "::/0"
  ip_protocol       = "-1"
}
