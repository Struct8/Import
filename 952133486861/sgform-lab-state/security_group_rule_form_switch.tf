removed {
  from = aws_vpc_security_group_ingress_rule.rule_grp_a_ingress_tcp_443
  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_vpc_security_group_egress_rule.rule_grp_a_egress_all_protocols
  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_vpc_security_group_ingress_rule.rule_grp_b_to_grp_a_tcp_8080
  lifecycle {
    destroy = false
  }
}

import {
  to = aws_security_group_rule.rule_grp_a_ingress_tcp_443
  id = "${aws_security_group.grp-a.id}_ingress_tcp_443_443_10.1.0.0/16"
}

import {
  to = aws_security_group_rule.rule_grp_a_egress_all_protocols
  id = "${aws_security_group.grp-a.id}_egress_all_0_0_0.0.0.0/0"
}

import {
  to = aws_security_group_rule.rule_grp_b_to_grp_a_tcp_8080
  id = "${aws_security_group.grp-a.id}_ingress_tcp_8080_8080_${aws_security_group.grp-b.id}"
}

removed {
  from = aws_vpc_security_group_ingress_rule.rule_grp_b_ingress_tcp_22
  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_vpc_security_group_ingress_rule.rule_grp_b_ingress_tcp_22_from_10_3_0_0_16
  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_vpc_security_group_egress_rule.rule_grp_b_egress_all_protocols
  lifecycle {
    destroy = false
  }
}

import {
  to = aws_security_group_rule.rule_grp_b_ingress_tcp_22
  id = "${aws_security_group.grp-b.id}_ingress_tcp_22_22_10.2.0.0/16_10.3.0.0/16"
}

import {
  to = aws_security_group_rule.rule_grp_b_egress_all_protocols
  id = "${aws_security_group.grp-b.id}_egress_all_0_0_0.0.0.0/0"
}
