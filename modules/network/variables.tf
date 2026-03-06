variable "name" { type = string }
variable "tags" { type = map(string) }
variable "azs"  { type = list(string) }

variable "vpc_cidr" { type = string }
variable "public_subnet_cidrs" { type = list(string) }
variable "private_app_subnet_cidrs" { type = list(string) }
variable "private_db_subnet_cidrs" { type = list(string) }
