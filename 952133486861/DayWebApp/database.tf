module "database" {
  source  = "terraform-aws-modules/rds-aurora/aws"
  version = "~> 9.0"

  name           = "${var.project}-db"
  engine         = "aurora-postgresql"
  engine_version = "16.8"
  instance_class = "db.t4g.medium"

  instances = merge(
    { writer = {} },
    { for name, reader in var.readers : name => {
      instance_class        = reader.class
      promotion_tier        = reader.tier
      apply_immediately     = reader.apply_immediately
      copy_tags_to_snapshot = reader.copy_tags_to_snapshot
    } }
  )

  vpc_id               = module.vpc.vpc_id
  db_subnet_group_name = module.vpc.database_subnet_group_name

  security_group_rules = {
    from_app = {
      source_security_group_id = aws_security_group.app.id
    }
  }

  master_username             = "app"
  manage_master_user_password = true
  storage_encrypted           = true
  apply_immediately           = true
  skip_final_snapshot         = true

  enabled_cloudwatch_logs_exports = ["postgresql"]
}

resource "aws_elasticache_subnet_group" "sessions" {
  name       = "${var.project}-sessions"
  subnet_ids = module.vpc.elasticache_subnets
}

resource "aws_elasticache_replication_group" "sessions" {
  replication_group_id       = "${var.project}-sessions"
  description                = "Sessions of the application"
  engine                     = "valkey"
  engine_version             = "8.0"
  node_type                  = "cache.t4g.micro"
  num_cache_clusters         = 2
  automatic_failover_enabled = true
  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
  subnet_group_name          = aws_elasticache_subnet_group.sessions.name
  security_group_ids         = [aws_security_group.sessions.id]
}

resource "aws_security_group" "sessions" {
  name_prefix = "${var.project}-sessions-"
  vpc_id      = module.vpc.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "sessions_from_app" {
  security_group_id            = aws_security_group.sessions.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 6379
  to_port                      = 6379
  ip_protocol                  = "tcp"
}
