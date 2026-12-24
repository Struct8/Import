module "rds_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "6.0.0"

  name        = "${local.name}-rds"
  description = "PostgreSQL access from the EKS nodes"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = {
    postgresql-from-nodes = {
      from_port                    = 5432
      to_port                      = 5432
      ip_protocol                  = "tcp"
      referenced_security_group_id = module.eks.node_security_group_id
      description                  = "PostgreSQL from the EKS nodes"
    }
  }
}

module "rds" {
  source  = "terraform-aws-modules/rds/aws"
  # 7.x requires Terraform 1.11.1; the Struct8 engine runs 1.5.7.
  version = "6.13.1"

  identifier = local.db_identifier

  engine               = "postgres"
  engine_version       = var.db_engine_version
  family               = "postgres${var.db_engine_version}"
  major_engine_version = var.db_engine_version
  instance_class       = var.db_instance_class

  allocated_storage = 20
  storage_type      = "gp3"

  db_name  = "app"
  username = "app_admin"
  port     = 5432

  # The master password lives in Secrets Manager, never in the code or in tfvars.
  manage_master_user_password = true

  db_subnet_group_name   = module.vpc.database_subnet_group_name
  vpc_security_group_ids = [module.rds_sg.id]

  multi_az                = false
  backup_retention_period = 1
  skip_final_snapshot     = true
  deletion_protection     = false
}
