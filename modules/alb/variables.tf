variable "name" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "allowed_http_cidrs" {
  type = list(string)
}

variable "core_container_port" {
  type = number
}

variable "view_container_port" {
  type = number
}

variable "core_health_check_path" {
  type = string
}

variable "view_health_check_path" {
  type = string
}