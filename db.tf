# RDS Subnet Group (Private subnets)
resource "aws_db_subnet_group" "main" {
  name       = "${var.environment}-3tier-db-subnet-group"
  subnet_ids = aws_subnet.private[*].id

  tags = {
    Name = "${var.environment}-3tier-db-subnet-group"
  }
}

# RDS Parameter Group (Optional: Customize if needed)
resource "aws_db_parameter_group" "main" {
  name   = "${var.environment}-3tier-db-params"
  family = "mysql8.0"

  parameter {
    name  = "character_set_server"
    value = "utf8mb4"
  }

  parameter {
    name  = "collation_server"
    value = "utf8mb4_unicode_ci"
  }

  tags = {
    Name = "${var.environment}-3tier-db-params"
  }
}

# RDS MySQL Instance
resource "aws_db_instance" "main" {
  allocated_storage         = 20
  storage_type              = "gp2"
  engine                    = "mysql"
  engine_version            = "8.0"
  instance_class            = "db.t3.micro"
  db_name                   = "appdb"
  username                  = var.db_username
  password                  = var.db_password
  parameter_group_name      = aws_db_parameter_group.main.name
  db_subnet_group_name      = aws_db_subnet_group.main.name
  vpc_security_group_ids    = [aws_security_group.db_sg.id]
  multi_az                  = true
  backup_retention_period   = 7
  backup_window             = "03:00-04:00"
  maintenance_window        = "sun:04:00-sun:05:00"
  deletion_protection       = false
  skip_final_snapshot       = true
  storage_encrypted         = true

  tags = {
    Name = "${var.environment}-3tier-db"
  }
}
