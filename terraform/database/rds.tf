# BANKKIM-23: the DB subnet group tells RDS which subnets it may use (2 private subnets in 2 AZs)
resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnets"
  subnet_ids = local.network.private_subnet_ids

  tags = {
    Name = "${var.project_name}-db-subnets"
  }
}

# BANKKIM-24 / BANKKIM-52: MySQL for staging, private, encrypted, Multi-AZ, backed up, password managed by AWS
resource "aws_db_instance" "staging" {
  identifier     = "${var.project_name}-staging-mysql"
  engine         = "mysql"
  engine_version = "8.4"
  instance_class = var.db_instance_class

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name                     = "bankapp"
  username                    = "bankapp_admin"
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [local.network.rds_sg_id]
  publicly_accessible    = false
  multi_az               = var.multi_az

  backup_retention_period    = 1
  backup_window              = "02:00-03:00"
  maintenance_window         = "sun:03:30-sun:04:30"
  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  deletion_protection = false
  skip_final_snapshot = true

  tags = {
    Name        = "${var.project_name}-staging-mysql"
    Environment = "staging"
  }
}
