output "cluster_name" { value = aws_ecs_cluster.this.name }
output "core_service_name" { value = aws_ecs_service.core.name }
output "view_service_name" { value = aws_ecs_service.view.name }

output "core_sg_id" { value = aws_security_group.core.id }
output "view_sg_id" { value = aws_security_group.view.id }

output "core_secret_arn" { value = aws_secretsmanager_secret.core_app.arn }
output "view_secret_arn" { value = aws_secretsmanager_secret.view_app.arn }
