output "core_service_public_ip" {
  description = "Public IP (Elastic IP) of the CarCore (Core Service) EC2 instance"
  value       = aws_eip.core_service.public_ip
}

output "view_service_public_ip" {
  description = "Public IP (Elastic IP) of the CarStoreView (Sales Service) EC2 instance"
  value       = aws_eip.view_service.public_ip
}

output "core_ecr_repository_url" {
  description = "ECR repository URL for CarCore (Core Service)"
  value       = aws_ecr_repository.core.repository_url
}

output "view_ecr_repository_url" {
  description = "ECR repository URL for CarStoreView (Sales Service)"
  value       = aws_ecr_repository.view.repository_url
}

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "core_service_instance_id" {
  description = "Instance ID of the CarCore EC2"
  value       = aws_instance.core_service.id
}

output "view_service_instance_id" {
  description = "Instance ID of the CarStoreView EC2"
  value       = aws_instance.view_service.id
}
