# CarStore Infra (Terraform) — modular

Este pacote cria:
- VPC (subnets públicas/privadas + NAT)
- ALB (roteamento /api/* -> core, default -> view)
- ECR (car-core, car-view)
- RDS Postgres (2 instâncias: core e view)
- ECS Fargate (1 cluster, 2 services)

## Como usar
```bash
terraform init
terraform plan
terraform apply
```

