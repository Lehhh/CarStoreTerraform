variable "aws_region" {
  type    = string
  default = "us-east-2"
}

variable "project_name" {
  type    = string
  default = "carstore"
}

variable "environment" {
  type    = string
  default = "prod"
}

# Networking
variable "vpc_cidr" {
  type    = string
  default = "10.40.0.0/16"
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.40.1.0/24", "10.40.2.0/24"]
}

variable "private_app_subnet_cidrs" {
  type    = list(string)
  default = ["10.40.11.0/24", "10.40.12.0/24"]
}

variable "private_db_subnet_cidrs" {
  type    = list(string)
  default = ["10.40.21.0/24", "10.40.22.0/24"]
}

variable "allowed_http_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

# ECS
variable "core_container_port" {
  type    = number
  default = 8080
}

variable "view_container_port" {
  type    = number
  default = 8080
}

variable "core_task_cpu" {
  type    = number
  default = 512
}

variable "core_task_memory" {
  type    = number
  default = 1024
}

variable "view_task_cpu" {
  type    = number
  default = 512
}

variable "view_task_memory" {
  type    = number
  default = 1024
}

variable "core_desired_count" {
  type    = number
  default = 1
}

variable "view_desired_count" {
  type    = number
  default = 1
}

variable "core_health_check_path" {
  type    = string
  default = "/actuator/health"
}

variable "view_health_check_path" {
  type    = string
  default = "/"
}

# RDS
variable "db_engine_version" {
  type    = string
  default = "16.4"
}

variable "db_instance_class" {
  type    = string
  default = "db.t4g.micro"
}

variable "db_allocated_storage" {
  type    = number
  default = 20
}

variable "db_max_allocated_storage" {
  type    = number
  default = 100
}

variable "core_db_name" {
  type    = string
  default = "carcore"
}

variable "view_db_name" {
  type    = string
  default = "carview"
}

variable "core_db_username" {
  type    = string
  default = "carcore_user"
}

variable "view_db_username" {
  type    = string
  default = "carview_user"
}

# App env / secrets
variable "spring_profiles_active" {
  type    = string
  default = "prod"
}

variable "core_admin_name" {
  type = string
}

variable "core_admin_cpf" {
  type = string
}

variable "core_admin_email" {
  type = string
}

variable "core_admin_password" {
  type      = string
  sensitive = true
}

variable "cognito_user_pool_id" {
  type = string
}

variable "cognito_client_id" {
  type = string
}

variable "cognito_client_secret" {
  type      = string
  sensitive = true
}

variable "view_flyway_enabled" {
  type    = bool
  default = true
}

variable "view_jpa_ddl_auto" {
  type    = string
  default = "validate"
}