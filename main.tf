module "network" {
  source = "./modules/network"

  name                     = local.name
  tags                     = local.tags
  azs                      = local.azs
  vpc_cidr                 = var.vpc_cidr
  public_subnet_cidrs      = var.public_subnet_cidrs
  private_app_subnet_cidrs = var.private_app_subnet_cidrs
  private_db_subnet_cidrs  = var.private_db_subnet_cidrs
}

module "rds" {
  source = "./modules/rds"

  name                = local.name
  tags                = local.tags
  vpc_id              = module.network.vpc_id
  db_subnet_ids       = module.network.private_db_subnet_ids
  db_engine_version   = var.db_engine_version
  db_instance_class   = var.db_instance_class
  allocated_storage   = var.db_allocated_storage
  max_allocated_storage = var.db_max_allocated_storage

  core_db_name        = var.core_db_name
  core_db_username    = var.core_db_username
  view_db_name        = var.view_db_name
  view_db_username    = var.view_db_username
}

module "alb" {
  source = "./modules/alb"

  name               = local.name
  tags               = local.tags
  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  allowed_http_cidrs = var.allowed_http_cidrs

  core_container_port = var.core_container_port
  view_container_port = var.view_container_port

  core_health_check_path = var.core_health_check_path
  view_health_check_path = var.view_health_check_path
}

module "ecs" {
  source = "./modules/ecs"

  name = local.name
  tags = local.tags

  aws_region = var.aws_region

  vpc_id                 = module.network.vpc_id
  private_app_subnet_ids = module.network.private_app_subnet_ids

  alb_sg_id         = module.alb.alb_sg_id
  core_tg_arn       = module.alb.core_tg_arn
  view_tg_arn       = module.alb.view_tg_arn
  listener_http_arn = module.alb.listener_http_arn

  core_image = "${data.aws_ecr_repository.car_core.repository_url}:latest"
  view_image = "${data.aws_ecr_repository.car_view.repository_url}:latest"

  core_container_port = var.core_container_port
  view_container_port = var.view_container_port
  core_task_cpu       = var.core_task_cpu
  core_task_memory    = var.core_task_memory
  view_task_cpu       = var.view_task_cpu
  view_task_memory    = var.view_task_memory
  core_desired_count  = var.core_desired_count
  view_desired_count  = var.view_desired_count

  core_db_endpoint = module.rds.core_endpoint
  view_db_endpoint = module.rds.view_endpoint

  core_db_name = var.core_db_name
  view_db_name = var.view_db_name

  spring_profiles_active = var.spring_profiles_active
  view_flyway_enabled    = var.view_flyway_enabled
  view_jpa_ddl_auto      = var.view_jpa_ddl_auto

  core_admin_name     = var.core_admin_name
  core_admin_cpf      = var.core_admin_cpf
  core_admin_email    = var.core_admin_email
  core_admin_password = var.core_admin_password

  cognito_user_pool_id = var.cognito_user_pool_id
  cognito_client_id    = var.cognito_client_id
  cognito_client_secret = var.cognito_client_secret

  core_db_username = var.core_db_username
  core_db_password = module.rds.core_password
  view_db_username = var.view_db_username
  view_db_password = module.rds.view_password

  alb_dns_name = module.alb.alb_dns_name
}
