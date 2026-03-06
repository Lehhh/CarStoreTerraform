variable "name" { type = string }
variable "tags" { type = map(string) }

variable "vpc_id" { type = string }
variable "db_subnet_ids" { type = list(string) }

variable "db_engine_version" { type = string }
variable "db_instance_class" { type = string }
variable "allocated_storage" { type = number }
variable "max_allocated_storage" { type = number }

variable "core_db_name" { type = string }
variable "core_db_username" { type = string }
variable "view_db_name" { type = string }
variable "view_db_username" { type = string }
