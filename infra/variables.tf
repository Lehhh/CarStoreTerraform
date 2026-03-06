variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Project name used as prefix for resources"
  type        = string
  default     = "carstore"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnets" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnets" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "availability_zones" {
  description = "Availability zones for subnets"
  type        = list(string)
  default     = ["us-east-2a", "us-east-2b"]
}

variable "instance_type" {
  description = "EC2 instance type for application servers"
  type        = string
  default     = "t3.small"
}

variable "ami_id" {
  description = "AMI ID for EC2 instances (Ubuntu 22.04 LTS us-east-2)"
  type        = string
  default     = "ami-0c55b159cbfafe1f0"
}

variable "key_pair_name" {
  description = "Name of the EC2 Key Pair for SSH access"
  type        = string
  default     = "carstore-key"
}

variable "core_app_port" {
  description = "Port exposed by the CarCore (Core Service)"
  type        = number
  default     = 8080
}

variable "view_app_port" {
  description = "Port exposed by the CarStoreView (Sales Service)"
  type        = number
  default     = 8081
}

variable "core_app_dir" {
  description = "Directory on EC2 where CarCore docker-compose files are stored"
  type        = string
  default     = "/opt/carstore"
}

variable "view_app_dir" {
  description = "Directory on EC2 where CarStoreView docker-compose files are stored"
  type        = string
  default     = "/opt/carstore-view"
}

variable "ecr_core_repo_name" {
  description = "ECR repository name for CarCore (Core Service)"
  type        = string
  default     = "car-core"
}

variable "ecr_view_repo_name" {
  description = "ECR repository name for CarStoreView (Sales Service)"
  type        = string
  default     = "carstore-view"
}

variable "docker_network_name" {
  description = "Name of the shared Docker network used by docker-compose services on each EC2"
  type        = string
  default     = "carstore_net"
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to SSH into EC2 instances. Restrict to your IP in production."
  type        = string
  default     = "0.0.0.0/0"
}
