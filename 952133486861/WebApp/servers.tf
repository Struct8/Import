data "aws_ssm_parameter" "image" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-arm64"
}

module "servers" {
  source  = "terraform-aws-modules/autoscaling/aws"
  version = "~> 9.0"

  name                = "${var.project}-app"
  min_size            = var.capacity.min
  max_size            = var.capacity.max
  desired_capacity    = var.capacity.desired
  vpc_zone_identifier = module.vpc.private_subnets
  health_check_type   = "ELB"

  image_id      = data.aws_ssm_parameter.image.insecure_value
  instance_type = "t4g.micro"
  user_data = base64encode(templatefile("${path.module}/templates/start.sh.tftpl", {
    database = module.database.cluster_endpoint
    cache    = aws_elasticache_replication_group.sessions.primary_endpoint_address
    secret   = aws_secretsmanager_secret.app.name
  }))

  security_groups = [aws_security_group.app.id]

  create_iam_instance_profile = true
  iam_role_name               = "${var.project}-app"
  iam_role_policies = {
    session = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    app     = aws_iam_policy.app.arn
  }

  traffic_source_attachments = {
    alb = {
      traffic_source_identifier = module.alb.target_groups["app"].arn
      traffic_source_type       = "elbv2"
    }
  }

  scaling_policies = {
    cpu = {
      policy_type = "TargetTrackingScaling"
      target_tracking_configuration = {
        predefined_metric_specification = {
          predefined_metric_type = "ASGAverageCPUUtilization"
        }
        target_value = 55
      }
    }
  }
}

resource "aws_security_group" "app" {
  name_prefix = "${var.project}-app-"
  vpc_id      = module.vpc.vpc_id

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = module.alb.security_group_id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_out" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
