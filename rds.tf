#RDS Subnet group
resource "aws_db_subnet_group" "postgresql_subnet" {
  name = "${var.project}-${var.environment}-postgresql-subnet"
  subnet_ids = [
    aws_subnet.private_1c.id,
    aws_subnet.private_1d.id
  ]

  tags = {
    Name    = "${var.project}-${var.environment}-postgresql-subnet"
    project = var.project
    Env     = var.environment
  }
}

#Sercret Manager
resource "aws_secretsmanager_secret" "rds" {
  name = "${var.project}/${var.environment}/rds/postgres"
}

resource "aws_secretsmanager_secret_version" "rds" {
  secret_id = aws_secretsmanager_secret.rds.id
  secret_string = jsonencode({
    username = "appuser"
    password = random_password.rds.result
  })
}


resource "random_password" "rds" {
  length  = 32
  special = true
}

#RDS
resource "aws_db_instance" "postgres" {
  engine         = "postgres"
  engine_version = "17.6"

  identifier = "${var.project}-${var.environment}-postgres"
  username = jsondecode(
    aws_secretsmanager_secret_version.rds.secret_string
  ).username

  password = jsondecode(
    aws_secretsmanager_secret_version.rds.secret_string
  ).password

  instance_class        = "db.t3.micro"
  allocated_storage     = 20
  max_allocated_storage = 50
  storage_type          = "gp2"
  storage_encrypted     = false

  multi_az               = false
  availability_zone      = "ap-northeast-1c"
  db_subnet_group_name   = aws_db_subnet_group.postgresql_subnet.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false
  port                   = 5432

  backup_window              = "04:00-05:00"
  backup_retention_period    = 7
  maintenance_window         = "Mon:05:00-Mon:06:00"
  auto_minor_version_upgrade = false

  deletion_protection = false
  skip_final_snapshot = true

  apply_immediately = true


  tags = {
    Name    = "${var.project}-${var.environment}-postgres"
    project = var.project
    Env     = var.environment
  }
}

