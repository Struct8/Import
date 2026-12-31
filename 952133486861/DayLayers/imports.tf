# Routes and security group rules that were blocks inside their table or group. They already exist in the account.
import {
  to = aws_route.route_public-rt1_to_ig_ipv4
  id = "rtb-0c824240221aa9572_0.0.0.0/0"
}

import {
  to = aws_route.route_public-rt2_to_ig_ipv4
  id = "rtb-0079de98cb443adda_0.0.0.0/0"
}

import {
  to = aws_route.route_private-rt1_to_ng1_ipv4
  id = "rtb-0f753ed01992f7305_0.0.0.0/0"
}

import {
  to = aws_route.route_private-rt2_to_ng2_ipv4
  id = "rtb-02a130897f3fbf384_0.0.0.0/0"
}

import {
  to = aws_route.route_private-rt3_to_ng1_ipv4
  id = "rtb-0fabe7ac66eb57472_0.0.0.0/0"
}

import {
  to = aws_route.route_private-rt4_to_ng2_ipv4
  id = "rtb-0a81cc38a87857709_0.0.0.0/0"
}

import {
  to = aws_vpc_security_group_ingress_rule.web-elb-sg_http
  id = "sgr-033b8e3c36c1be8b6"
}

import {
  to = aws_vpc_security_group_egress_rule.web-elb-sg_all-ipv4
  id = "sgr-0294b0b71656852da"
}

import {
  to = aws_vpc_security_group_ingress_rule.app-elb-sg_from-Web-SG
  id = "sgr-0a069bf351c66aba3"
}

import {
  to = aws_vpc_security_group_egress_rule.app-elb-sg_all-ipv4
  id = "sgr-05ad04a563f6aa042"
}

import {
  to = aws_vpc_security_group_ingress_rule.Web-SG_my-ip
  id = "sgr-0248bdb691368f915"
}

import {
  to = aws_vpc_security_group_ingress_rule.Web-SG_from-web-elb-sg
  id = "sgr-0d812e71dca0875c0"
}

import {
  to = aws_vpc_security_group_egress_rule.Web-SG_all-ipv4
  id = "sgr-09da06515a0ef06f2"
}

import {
  to = aws_vpc_security_group_egress_rule.Web-SG_all-ipv6
  id = "sgr-0fa506a5bd4e16ac8"
}

import {
  to = aws_vpc_security_group_ingress_rule.App-SG_from-app-elb-sg
  id = "sgr-096221f33ece62cb5"
}

import {
  to = aws_vpc_security_group_ingress_rule.App-SG_my-ip
  id = "sgr-03ea294d0708fc8a7"
}

import {
  to = aws_vpc_security_group_egress_rule.App-SG_all-ipv4
  id = "sgr-07767bf6829122b86"
}

import {
  to = aws_vpc_security_group_egress_rule.App-SG_all-ipv6
  id = "sgr-0f0d93ef8e6875f21"
}

import {
  to = aws_vpc_security_group_ingress_rule.Database-SG_from-App-SG
  id = "sgr-0c29339d8833183e3"
}

import {
  to = aws_vpc_security_group_egress_rule.Database-SG_all-ipv4
  id = "sgr-028a0bc499135e454"
}

import {
  to = aws_vpc_security_group_egress_rule.Database-SG_all-ipv6
  id = "sgr-07935fade13e9a31e"
}
