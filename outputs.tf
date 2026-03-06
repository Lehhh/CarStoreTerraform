output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "ecr_repository_urls" {
  value = {
    "car-core" = data.aws_ecr_repository.car_core.repository_url
    "car-view" = data.aws_ecr_repository.car_view.repository_url
  }
}

output "core_rds_endpoint" {
  value = module.rds.core_endpoint
}

output "view_rds_endpoint" {
  value = module.rds.view_endpoint
}

output "ecs_cluster_name" {
  value = module.ecs.cluster_name
}

output "ecs_core_service_name" {
  value = module.ecs.core_service_name
}

output "ecs_view_service_name" {
  value = module.ecs.view_service_name
}
