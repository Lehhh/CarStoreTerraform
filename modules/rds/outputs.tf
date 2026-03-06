output "core_endpoint" {
  value = aws_db_instance.core.address
}

output "view_endpoint" {
  value = aws_db_instance.view.address
}

output "core_password" {
  value     = random_password.core.result
  sensitive = true
}

output "view_password" {
  value     = random_password.view.result
  sensitive = true
}

output "core_sg_id" {
  value = aws_security_group.core.id
}

output "view_sg_id" {
  value = aws_security_group.view.id
}
