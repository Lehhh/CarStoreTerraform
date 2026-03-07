variable "name" { type = string }
variable "tags" { type = map(string) }
variable "aws_region" { type = string }

variable "vpc_id" { type = string }
variable "private_app_subnet_ids" { type = list(string) }

variable "alb_sg_id" { type = string }
variable "core_tg_arn" { type = string }
variable "view_tg_arn" { type = string }
variable "listener_http_arn" { type = string }

variable "core_image" { type = string }
variable "view_image" { type = string }

variable "core_container_port" { type = number }
variable "view_container_port" { type = number }

variable "core_task_cpu" { type = number }
variable "core_task_memory" { type = number }
variable "view_task_cpu" { type = number }
variable "view_task_memory" { type = number }

variable "core_desired_count" { type = number }
variable "view_desired_count" { type = number }

variable "core_db_endpoint" { type = string }
variable "view_db_endpoint" { type = string }
variable "core_db_name" { type = string }
variable "view_db_name" { type = string }

variable "spring_profiles_active" { type = string }
variable "view_flyway_enabled" { type = bool }
variable "view_jpa_ddl_auto" { type = string }

variable "core_admin_email" { type = string }

variable "core_admin_password" {
  type      = string
  sensitive = true
}

variable "core_admin_name" { type = string }
variable "core_admin_cpf"  { type = string }

variable "cognito_user_pool_id" { type = string }
variable "cognito_client_id"    { type = string }

variable "cognito_client_secret" {
  type      = string
  sensitive = true
}

variable "core_db_username" { type = string }

variable "core_db_password" {
  type      = string
  sensitive = true
}

variable "view_db_username" { type = string }

variable "view_db_password" {
  type      = string
  sensitive = true
}

variable "alb_dns_name" { type = string }

