resource "random_password" "core" {
  length  = 24
  special = false
}

resource "random_password" "view" {
  length  = 24
  special = false
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.name}-db-subnet-group"
  subnet_ids = var.db_subnet_ids

  tags = merge(var.tags, { Name = "${var.name}-db-subnet-group" })
}

resource "aws_security_group" "core" {
  name        = "${var.name}-rds-core-sg"
  description = "RDS core SG (allow from ECS core SG)"
  vpc_id      = var.vpc_id

  # Ingress is attached by ecs module via sg rule (keeps module decoupled)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name}-rds-core-sg" })
}

resource "aws_security_group" "view" {
  name        = "${var.name}-rds-view-sg"
  description = "RDS view SG (allow from ECS view SG)"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name}-rds-view-sg" })
}

resource "aws_db_instance" "core" {
  identifier             = "${var.name}-core-postgres"
  engine                 = "postgres"
  instance_class         = var.db_instance_class
  allocated_storage      = var.allocated_storage
  max_allocated_storage  = var.max_allocated_storage

  db_name                = var.core_db_name
  username               = var.core_db_username
  password               = random_password.core.result
  port                   = 5432

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.core.id]

  publicly_accessible    = false
  multi_az               = false
  skip_final_snapshot    = true
  deletion_protection    = false

  tags = merge(var.tags, { Name = "${var.name}-core-postgres" })
}

resource "aws_db_instance" "view" {
  identifier             = "${var.name}-view-postgres"
  engine                 = "postgres"
  instance_class         = var.db_instance_class
  allocated_storage      = var.allocated_storage
  max_allocated_storage  = var.max_allocated_storage

  db_name                = var.view_db_name
  username               = var.view_db_username
  password               = random_password.view.result
  port                   = 5432

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.view.id]

  publicly_accessible    = false
  multi_az               = false
  skip_final_snapshot    = true
  deletion_protection    = false

  tags = merge(var.tags, { Name = "${var.name}-view-postgres" })
}
