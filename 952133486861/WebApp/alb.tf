module "alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "~> 10.0"

  name                       = var.project
  vpc_id                     = module.vpc.vpc_id
  subnets                    = module.vpc.public_subnets
  enable_deletion_protection = false

  security_group_ingress_rules = {
    http = {
      from_port   = 80
      to_port     = 80
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  security_group_egress_rules = {
    app = {
      ip_protocol = "-1"
      cidr_ipv4   = module.vpc.vpc_cidr_block
    }
  }

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      forward  = { target_group_key = "app" }

      rules = {
        maintenance = {
          priority   = 10
          conditions = [{ path_pattern = { values = ["/admin/*"] } }]
          actions = [{
            fixed_response = {
              content_type = "text/plain"
              message_body = "Not here"
              status_code  = "404"
            }
          }]
        }
      }
    }
  }

  target_groups = {
    app = {
      name_prefix       = "app-"
      protocol          = "HTTP"
      port              = 8080
      target_type       = "instance"
      create_attachment = false

      health_check = {
        path     = "/health"
        interval = 20
        matcher  = "200"
      }
    }
  }
}
