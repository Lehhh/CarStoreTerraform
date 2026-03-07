resource "aws_cloudwatch_log_group" "core" {
  name              = "/ecs/${var.name}/core"
  retention_in_days = 14
  tags              = var.tags
}

resource "aws_cloudwatch_log_group" "view" {
  name              = "/ecs/${var.name}/view"
  retention_in_days = 14
  tags              = var.tags
}

data "aws_iam_policy_document" "ecs_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "execution" {
  name               = "${var.name}-ecs-execution-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "execution" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role" "task" {
  name               = "${var.name}-ecs-task-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume.json
  tags               = var.tags
}

# Secrets (one per service)
resource "aws_secretsmanager_secret" "core_app" {
  name_prefix             = "${var.name}/core/app-"
  recovery_window_in_days = 0
  tags                    = var.tags
}

resource "aws_secretsmanager_secret_version" "core_app" {
  secret_id = aws_secretsmanager_secret.core_app.id

  secret_string = jsonencode({
    DB_USER              = var.core_db_username
    DB_PASS              = var.core_db_password
    ADMIN_NAME           = var.core_admin_name
    ADMIN_CPF            = var.core_admin_cpf
    ADMIN_EMAIL          = var.core_admin_email
    ADMIN_PASSWORD       = var.core_admin_password
    COGNITO_USER_POOL_ID = var.cognito_user_pool_id
    COGNITO_CLIENT_ID    = var.cognito_client_id
    COGNITO_CLIENT_SECRET = var.cognito_client_secret
  })
}

resource "aws_secretsmanager_secret" "view_app" {
  name_prefix             = "${var.name}/view/app-"
  recovery_window_in_days = 0
  tags                    = var.tags
}

resource "aws_secretsmanager_secret_version" "view_app" {
  secret_id = aws_secretsmanager_secret.view_app.id

  secret_string = jsonencode({
    DB_USER              = var.view_db_username
    DB_PASS              = var.view_db_password
    COGNITO_USER_POOL_ID = var.cognito_user_pool_id
  })
}

data "aws_iam_policy_document" "secrets_access" {
  statement {
    actions   = ["secretsmanager:GetSecretValue", "kms:Decrypt"]
    resources = [
      aws_secretsmanager_secret.core_app.arn,
      aws_secretsmanager_secret.view_app.arn
    ]
  }
}

resource "aws_iam_role_policy" "execution_secrets" {
  name   = "${var.name}-ecs-exec-secrets"
  role   = aws_iam_role.execution.id
  policy = data.aws_iam_policy_document.secrets_access.json
}

# Security groups for services
resource "aws_security_group" "core" {
  name        = "${var.name}-ecs-core-sg"
  description = "ECS core SG"
  vpc_id      = var.vpc_id

  ingress {
    description     = "From ALB"
    from_port       = var.core_container_port
    to_port         = var.core_container_port
    protocol        = "tcp"
    security_groups = [var.alb_sg_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name}-ecs-core-sg" })
}

resource "aws_security_group" "view" {
  name        = "${var.name}-ecs-view-sg"
  description = "ECS view SG"
  vpc_id      = var.vpc_id

  ingress {
    description     = "From ALB"
    from_port       = var.view_container_port
    to_port         = var.view_container_port
    protocol        = "tcp"
    security_groups = [var.alb_sg_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name}-ecs-view-sg" })
}

# Cluster
resource "aws_ecs_cluster" "this" {
  name = "${var.name}-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  tags = var.tags
}

# Task definitions
resource "aws_ecs_task_definition" "core" {
  family                   = "${var.name}-core"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = tostring(var.core_task_cpu)
  memory                   = tostring(var.core_task_memory)
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.task.arn

  container_definitions = jsonencode([
    {
      name      = "carstore-core"
      image     = var.core_image
      essential = true

      portMappings = [
        { containerPort = var.core_container_port, hostPort = var.core_container_port, protocol = "tcp" }
      ]
      environment = [
        { name = "SPRING_PROFILES_ACTIVE", value = var.spring_profiles_active },
        { name = "AWS_REGION", value = var.aws_region },
        { name = "DB_URL", value = "jdbc:postgresql://${var.core_db_endpoint}:5432/${var.core_db_name}" },
        { name = "CARSTORE_VIEW_BASE_URL", value = "http://${var.alb_dns_name}" }
      ]

      secrets = [
        { name = "DB_USER",               valueFrom = "${aws_secretsmanager_secret.core_app.arn}:DB_USER::" },
        { name = "DB_PASS",               valueFrom = "${aws_secretsmanager_secret.core_app.arn}:DB_PASS::" },
        { name = "ADMIN_NAME",            valueFrom = "${aws_secretsmanager_secret.core_app.arn}:ADMIN_NAME::" },
        { name = "ADMIN_CPF",             valueFrom = "${aws_secretsmanager_secret.core_app.arn}:ADMIN_CPF::" },
        { name = "ADMIN_EMAIL",           valueFrom = "${aws_secretsmanager_secret.core_app.arn}:ADMIN_EMAIL::" },
        { name = "ADMIN_PASSWORD",        valueFrom = "${aws_secretsmanager_secret.core_app.arn}:ADMIN_PASSWORD::" },
        { name = "COGNITO_USER_POOL_ID",  valueFrom = "${aws_secretsmanager_secret.core_app.arn}:COGNITO_USER_POOL_ID::" },
        { name = "COGNITO_CLIENT_ID",     valueFrom = "${aws_secretsmanager_secret.core_app.arn}:COGNITO_CLIENT_ID::" },
        { name = "COGNITO_CLIENT_SECRET", valueFrom = "${aws_secretsmanager_secret.core_app.arn}:COGNITO_CLIENT_SECRET::" }
      ]


      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.core.name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "ecs"
        }
      }
    }
  ])

  tags = var.tags
}

resource "aws_ecs_task_definition" "view" {
  family                   = "${var.name}-view"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = tostring(var.view_task_cpu)
  memory                   = tostring(var.view_task_memory)
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.task.arn

  container_definitions = jsonencode([
    {
      name      = "carstore-view"
      image     = var.view_image
      essential = true

      portMappings = [
        { containerPort = var.view_container_port, hostPort = var.view_container_port, protocol = "tcp" }
      ]

      environment = [
        { name = "SERVER_PORT", value = tostring(var.view_container_port) },
        { name = "AWS_REGION", value = var.aws_region },
        { name = "CORE_BASE_URL", value = "http://${var.alb_dns_name}/api" },
        { name = "DB_URL", value = "jdbc:postgresql://${var.view_db_endpoint}:5432/${var.view_db_name}" },
        { name = "FLYWAY_ENABLED", value = var.view_flyway_enabled ? "true" : "false" },
        { name = "JPA_DDL_AUTO", value = var.view_jpa_ddl_auto }
      ]

      secrets = [
        { name = "DB_USER",              valueFrom = "${aws_secretsmanager_secret.view_app.arn}:DB_USER::" },
        { name = "DB_PASS",              valueFrom = "${aws_secretsmanager_secret.view_app.arn}:DB_PASS::" },
        { name = "COGNITO_USER_POOL_ID", valueFrom = "${aws_secretsmanager_secret.view_app.arn}:COGNITO_USER_POOL_ID::" }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.view.name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "ecs"
        }
      }
    }
  ])

  tags = var.tags
}

# Services
resource "aws_ecs_service" "core" {
  name            = "${var.name}-core-svc"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.core.arn
  desired_count   = var.core_desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.private_app_subnet_ids
    security_groups  = [aws_security_group.core.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.core_tg_arn
    container_name   = "carstore-core"
    container_port   = var.core_container_port
  }

  depends_on = [var.listener_http_arn]
  tags       = var.tags
}

resource "aws_ecs_service" "view" {
  name            = "${var.name}-view-svc"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.view.arn
  desired_count   = var.view_desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.private_app_subnet_ids
    security_groups  = [aws_security_group.view.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.view_tg_arn
    container_name   = "carstore-view"
    container_port   = var.view_container_port
  }

  depends_on = [var.listener_http_arn]
  tags       = var.tags
}
