resource "aws_db_instance" "wpbench2-db" {
  db_name                     = "wordpress"
  db_subnet_group_name        = aws_db_subnet_group.subnet_group_wpbench2-db.name
  allocated_storage           = 20
  backup_retention_period     = 7
  copy_tags_to_snapshot       = true
  engine                      = "mysql"
  engine_lifecycle_support    = "open-source-rds-extended-support-disabled"
  engine_version              = "8.0"
  identifier                  = "wpbench2-db"
  instance_class              = "db.t3.micro"
  manage_master_user_password = true
  max_allocated_storage       = 100
  multi_az                    = true
  skip_final_snapshot         = true
  storage_encrypted           = true
  storage_type                = "gp3"
  upgrade_storage_config      = false
  username                    = "admin"
  vpc_security_group_ids      = [aws_security_group.db_instance_wpbench2-db_group.id]
  tags = {
    Name           = "wpbench2-db"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}

resource "aws_db_subnet_group" "subnet_group_wpbench2-db" {
  name       = "wpbench2-db-subnet-group"
  subnet_ids = [aws_subnet.wpbench2-data-a.id, aws_subnet.wpbench2-data-b.id]
  tags = {
    Name           = "subnet_group_wpbench2-db"
    State          = "wpbench2"
    Struct8Creator = "Contato Struct"
    Project        = "wpbench2"
  }
}
