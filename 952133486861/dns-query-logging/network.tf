resource "aws_vpc" "vpc-pedidos" {
  cidr_block           = "10.50.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  instance_tenancy     = "default"
  tags = {
    Name           = "vpc-pedidos"
    State          = "dns-query-logging"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_subnet" "snet-app-a" {
  vpc_id                  = aws_vpc.vpc-pedidos.id
  availability_zone       = "us-west-2a"
  cidr_block              = "10.50.1.0/24"
  map_public_ip_on_launch = false
  tags = {
    Name           = "snet-app-a"
    State          = "dns-query-logging"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_route53_resolver_firewall_domain_list" "dominios-bloqueados" {
  name    = "dominios-bloqueados"
  domains = ["malware.example.com.", "*.badsite.example."]
  tags = {
    Name           = "dominios-bloqueados"
    State          = "dns-query-logging"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_route53_resolver_firewall_rule" "BlockRule" {
  firewall_domain_list_id = aws_route53_resolver_firewall_domain_list.dominios-bloqueados.id
  firewall_rule_group_id  = aws_route53_resolver_firewall_rule_group.fw-pedidos.id
  name                    = "BlockRule"
  action                  = "BLOCK"
  block_response          = "NODATA"
  priority                = 100
}

resource "aws_route53_resolver_firewall_rule_group" "fw-pedidos" {
  name = "fw-pedidos"
  tags = {
    Name           = "fw-pedidos"
    State          = "dns-query-logging"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_route53_resolver_firewall_rule_group_association" "DnsFirewallVpc" {
  firewall_rule_group_id = aws_route53_resolver_firewall_rule_group.fw-pedidos.id
  name                   = "DnsFirewallVpc"
  vpc_id                 = aws_vpc.vpc-pedidos.id
  priority               = 101
  tags = {
    Name           = "DnsFirewallVpc"
    State          = "dns-query-logging"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_route53_resolver_query_log_config" "qlog-pedidos" {
  name            = "qlog-pedidos"
  destination_arn = aws_cloudwatch_log_group.dns-queries.arn
  tags = {
    Name           = "qlog-pedidos"
    State          = "dns-query-logging"
    Struct8Creator = "Contato Struct"
  }
  depends_on = [aws_cloudwatch_log_resource_policy.dns-queries_logdelivery]
}

resource "aws_route53_resolver_query_log_config_association" "aws_route53_resolver_query_log_config_association_vpc_pedidos_qlog_pedidos" {
  resolver_query_log_config_id = aws_route53_resolver_query_log_config.qlog-pedidos.id
  resource_id                  = aws_vpc.vpc-pedidos.id
  tags = {
    Name           = "aws_route53_resolver_query_log_config_association_vpc_pedidos_qlog_pedidos"
    State          = "dns-query-logging"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_security_group" "instance_ec2-pedidos_group" {
  name                   = "instance_ec2-pedidos_group"
  vpc_id                 = aws_vpc.vpc-pedidos.id
  revoke_rules_on_delete = false
  tags = {
    Name           = "instance_ec2-pedidos_group"
    State          = "dns-query-logging"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_security_group_rule" "rule_instance_ec2_pedidos_group_egress_all_protocols" {
  security_group_id = aws_security_group.instance_ec2-pedidos_group.id
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 0
  protocol          = "-1"
  to_port           = 0
  type              = "egress"
}
