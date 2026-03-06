# Allow ECS services to reach their respective RDS instances (port 5432)

resource "aws_security_group_rule" "rds_core_from_ecs_core" {
  type                     = "ingress"
  security_group_id        = module.rds.core_sg_id
  from_port                = 5432
  to_port                  = 5432
  protocol                 = "tcp"
  source_security_group_id = module.ecs.core_sg_id
  description              = "Postgres from ECS core"
}

resource "aws_security_group_rule" "rds_view_from_ecs_view" {
  type                     = "ingress"
  security_group_id        = module.rds.view_sg_id
  from_port                = 5432
  to_port                  = 5432
  protocol                 = "tcp"
  source_security_group_id = module.ecs.view_sg_id
  description              = "Postgres from ECS view"
}
