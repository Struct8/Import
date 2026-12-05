resource "aws_vpc" "wpbench2-vpc" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  instance_tenancy     = "default"
  tags = {
    Name           = "wpbench2-vpc"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_subnet" "wpbench2-app-a" {
  vpc_id                  = aws_vpc.wpbench2-vpc.id
  availability_zone       = "us-west-2a"
  cidr_block              = "10.20.10.0/24"
  map_public_ip_on_launch = false
  tags = {
    Name           = "wpbench2-app-a"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_subnet" "wpbench2-app-b" {
  vpc_id                  = aws_vpc.wpbench2-vpc.id
  availability_zone       = "us-west-2b"
  cidr_block              = "10.20.11.0/24"
  map_public_ip_on_launch = false
  tags = {
    Name           = "wpbench2-app-b"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_subnet" "wpbench2-data-a" {
  vpc_id                  = aws_vpc.wpbench2-vpc.id
  availability_zone       = "us-west-2a"
  cidr_block              = "10.20.20.0/24"
  map_public_ip_on_launch = false
  tags = {
    Name           = "wpbench2-data-a"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_subnet" "wpbench2-data-b" {
  vpc_id                  = aws_vpc.wpbench2-vpc.id
  availability_zone       = "us-west-2b"
  cidr_block              = "10.20.21.0/24"
  map_public_ip_on_launch = false
  tags = {
    Name           = "wpbench2-data-b"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_subnet" "wpbench2-public-a" {
  vpc_id                  = aws_vpc.wpbench2-vpc.id
  availability_zone       = "us-west-2a"
  cidr_block              = "10.20.0.0/24"
  map_public_ip_on_launch = false
  tags = {
    Name           = "wpbench2-public-a"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_subnet" "wpbench2-public-b" {
  vpc_id                  = aws_vpc.wpbench2-vpc.id
  availability_zone       = "us-west-2b"
  cidr_block              = "10.20.1.0/24"
  map_public_ip_on_launch = false
  tags = {
    Name           = "wpbench2-public-b"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_internet_gateway" "wpbench2-igw" {
  vpc_id = aws_vpc.wpbench2-vpc.id
  tags = {
    Name           = "wpbench2-igw"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_nat_gateway" "wpbench2-nat" {
  allocation_id     = aws_eip.wpbench2-nat-eip.id
  subnet_id         = aws_subnet.wpbench2-public-a.id
  availability_mode = "zonal"
  tags = {
    Name           = "wpbench2-nat"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
  depends_on = [aws_internet_gateway.wpbench2-igw]
}

resource "aws_route" "route_wpbench2-rt-app_to_wpbench2-nat_ipv4" {
  nat_gateway_id         = aws_nat_gateway.wpbench2-nat.id
  route_table_id         = aws_route_table.wpbench2-rt-app.id
  destination_cidr_block = "0.0.0.0/0"
}

resource "aws_route" "route_wpbench2-rt-public_to_wpbench2-igw_ipv4" {
  gateway_id             = aws_internet_gateway.wpbench2-igw.id
  route_table_id         = aws_route_table.wpbench2-rt-public.id
  destination_cidr_block = "0.0.0.0/0"
}

resource "aws_route53_record" "Route53_Record_wpbench2-cert_sub2_cloudman_pro" {
  for_each = {
    for dvo in aws_acm_certificate.wpbench2-cert.domain_validation_options : dvo.domain_name => dvo
    if dvo.domain_name == "sub2.cloudman.pro"
  }
  name            = each.value.resource_record_name
  zone_id         = data.aws_route53_zone.wpbench2-zone.zone_id
  allow_overwrite = true
  records         = [each.value.resource_record_value]
  ttl             = 300
  type            = each.value.resource_record_type
}

resource "aws_route53_record" "alias_a_aws_lb_wpbench2-alb_sub2_cloudman_pro" {
  name    = "sub2.cloudman.pro"
  zone_id = data.aws_route53_zone.wpbench2-zone.zone_id
  type    = "A"
  alias {
    name                   = aws_lb.wpbench2-alb.dns_name
    zone_id                = aws_lb.wpbench2-alb.zone_id
    evaluate_target_health = true
  }
}

resource "aws_route_table" "wpbench2-rt-app" {
  vpc_id = aws_vpc.wpbench2-vpc.id
  tags = {
    Name           = "wpbench2-rt-app"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_route_table" "wpbench2-rt-data" {
  vpc_id = aws_vpc.wpbench2-vpc.id
  tags = {
    Name           = "wpbench2-rt-data"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_route_table" "wpbench2-rt-public" {
  vpc_id = aws_vpc.wpbench2-vpc.id
  tags = {
    Name           = "wpbench2-rt-public"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_route_table_association" "aws_route_table_association_wpbench2_app_a_wpbench2_rt_app" {
  route_table_id = aws_route_table.wpbench2-rt-app.id
  subnet_id      = aws_subnet.wpbench2-app-a.id
}

resource "aws_route_table_association" "aws_route_table_association_wpbench2_app_b_wpbench2_rt_app" {
  route_table_id = aws_route_table.wpbench2-rt-app.id
  subnet_id      = aws_subnet.wpbench2-app-b.id
}

resource "aws_route_table_association" "aws_route_table_association_wpbench2_data_a_wpbench2_rt_data" {
  route_table_id = aws_route_table.wpbench2-rt-data.id
  subnet_id      = aws_subnet.wpbench2-data-a.id
}

resource "aws_route_table_association" "aws_route_table_association_wpbench2_data_b_wpbench2_rt_data" {
  route_table_id = aws_route_table.wpbench2-rt-data.id
  subnet_id      = aws_subnet.wpbench2-data-b.id
}

resource "aws_route_table_association" "aws_route_table_association_wpbench2_public_a_wpbench2_rt_public" {
  route_table_id = aws_route_table.wpbench2-rt-public.id
  subnet_id      = aws_subnet.wpbench2-public-a.id
}

resource "aws_route_table_association" "aws_route_table_association_wpbench2_public_b_wpbench2_rt_public" {
  route_table_id = aws_route_table.wpbench2-rt-public.id
  subnet_id      = aws_subnet.wpbench2-public-b.id
}

resource "aws_security_group" "autoscaling_group_wpbench2-asg_group" {
  name                   = "autoscaling_group_wpbench2-asg_group"
  vpc_id                 = aws_vpc.wpbench2-vpc.id
  revoke_rules_on_delete = false
  tags = {
    Name           = "autoscaling_group_wpbench2-asg_group"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_security_group" "db_instance_wpbench2-db_group" {
  name                   = "db_instance_wpbench2-db_group"
  vpc_id                 = aws_vpc.wpbench2-vpc.id
  revoke_rules_on_delete = false
  tags = {
    Name           = "db_instance_wpbench2-db_group"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_security_group" "efs_file_system_wpbench2-efs_group" {
  name                   = "efs_file_system_wpbench2-efs_group"
  vpc_id                 = aws_vpc.wpbench2-vpc.id
  revoke_rules_on_delete = false
  tags = {
    Name           = "efs_file_system_wpbench2-efs_group"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_security_group" "lb_wpbench2-alb_group" {
  name                   = "lb_wpbench2-alb_group"
  vpc_id                 = aws_vpc.wpbench2-vpc.id
  description            = "wpbench2 ALB"
  revoke_rules_on_delete = false
}

resource "aws_security_group_rule" "rule_autoscaling_group_wpbench2_asg_group_egress_all_protocols" {
  security_group_id = aws_security_group.autoscaling_group_wpbench2-asg_group.id
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 0
  protocol          = "-1"
  to_port           = 0
  type              = "egress"
}

resource "aws_security_group_rule" "rule_autoscaling_group_wpbench2_asg_group_to_db_instance_wpbench2_db_group_tcp_3306" {
  security_group_id        = aws_security_group.db_instance_wpbench2-db_group.id
  source_security_group_id = aws_security_group.autoscaling_group_wpbench2-asg_group.id
  description              = "Allow from autoscaling_group_wpbench2-asg_group (tcp:3306-3306)"
  from_port                = 3306
  protocol                 = "tcp"
  to_port                  = 3306
  type                     = "ingress"
}

resource "aws_security_group_rule" "rule_autoscaling_group_wpbench2_asg_group_to_efs_file_system_wpbench2_efs_group_tcp_2049" {
  security_group_id        = aws_security_group.efs_file_system_wpbench2-efs_group.id
  source_security_group_id = aws_security_group.autoscaling_group_wpbench2-asg_group.id
  description              = "Allow from autoscaling_group_wpbench2-asg_group (tcp:2049-2049)"
  from_port                = 2049
  protocol                 = "tcp"
  to_port                  = 2049
  type                     = "ingress"
}

resource "aws_security_group_rule" "rule_db_instance_wpbench2_db_group_egress_all_protocols" {
  security_group_id = aws_security_group.db_instance_wpbench2-db_group.id
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 0
  protocol          = "-1"
  to_port           = 0
  type              = "egress"
}

resource "aws_security_group_rule" "rule_efs_file_system_wpbench2_efs_group_egress_all_protocols" {
  security_group_id = aws_security_group.efs_file_system_wpbench2-efs_group.id
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 0
  protocol          = "-1"
  to_port           = 0
  type              = "egress"
}

resource "aws_security_group_rule" "rule_lb_wpbench2_alb_group_egress_all_protocols" {
  security_group_id = aws_security_group.lb_wpbench2-alb_group.id
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 0
  protocol          = "-1"
  to_port           = 0
  type              = "egress"
}

resource "aws_security_group_rule" "rule_lb_wpbench2_alb_group_ingress_tcp_443" {
  security_group_id = aws_security_group.lb_wpbench2-alb_group.id
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "HTTPS"
  from_port         = 443
  protocol          = "tcp"
  to_port           = 443
  type              = "ingress"
}

resource "aws_security_group_rule" "rule_lb_wpbench2_alb_group_ingress_tcp_80" {
  security_group_id = aws_security_group.lb_wpbench2-alb_group.id
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "HTTP"
  from_port         = 80
  protocol          = "tcp"
  to_port           = 80
  type              = "ingress"
}

resource "aws_security_group_rule" "rule_lb_wpbench2_alb_group_to_autoscaling_group_wpbench2_asg_group_tcp_80" {
  security_group_id        = aws_security_group.autoscaling_group_wpbench2-asg_group.id
  source_security_group_id = aws_security_group.lb_wpbench2-alb_group.id
  description              = "Allow from lb_wpbench2-alb_group (tcp:80-80)"
  from_port                = 80
  protocol                 = "tcp"
  to_port                  = 80
  type                     = "ingress"
}

resource "aws_eip" "wpbench2-nat-eip" {
  tags = {
    Name           = "wpbench2-nat-eip"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_lb" "wpbench2-alb" {
  name               = "wpbench2-alb"
  idle_timeout       = 60
  load_balancer_type = "application"
  security_groups    = [aws_security_group.lb_wpbench2-alb_group.id]
  subnets            = [aws_subnet.wpbench2-public-a.id, aws_subnet.wpbench2-public-b.id]
  tags = {
    Name           = "wpbench2-alb"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_lb_listener" "wpbench2-http" {
  load_balancer_arn                    = aws_lb.wpbench2-alb.arn
  port                                 = 80
  protocol                             = "HTTP"
  routing_http_response_server_enabled = true
  default_action {
    order = 1
    type  = "redirect"
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
  tags = {
    Name           = "wpbench2-http"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_lb_listener" "wpbench2-https" {
  certificate_arn                      = aws_acm_certificate_validation.Validation_wpbench2-cert.certificate_arn
  load_balancer_arn                    = aws_lb.wpbench2-alb.arn
  port                                 = 443
  protocol                             = "HTTPS"
  routing_http_response_server_enabled = true
  ssl_policy                           = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  default_action {
    order            = 1
    target_group_arn = aws_lb_target_group.wpbench2-tg.arn
    type             = "forward"
    forward {
      target_group {
        arn = aws_lb_target_group.wpbench2-tg.arn
      }
    }
  }
  tags = {
    Name           = "wpbench2-https"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_lb_target_group" "wpbench2-tg" {
  name                          = "wpbench2-tg"
  vpc_id                        = aws_vpc.wpbench2-vpc.id
  deregistration_delay          = "300"
  ip_address_type               = "ipv4"
  load_balancing_algorithm_type = "round_robin"
  port                          = 80
  protocol                      = "HTTP"
  target_type                   = "instance"
  health_check {
    enabled  = true
    matcher  = "200-399"
    path     = "/wp-login.php"
    protocol = "HTTP"
  }
  tags = {
    Name           = "wpbench2-tg"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}
