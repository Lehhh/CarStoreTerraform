# 🚗 CarStoreTerraform — Infraestrutura AWS (Fase 5 FIAP)

Repositório de infraestrutura como código (IaC) usando **Terraform** para provisionamento da infraestrutura AWS da plataforma **CarStore**, como parte da **Fase 5 — Pós Tech FIAP, turma SOAT7**.

---

## 🏗️ Arquitetura

A plataforma CarStore é composta por dois microsserviços independentes:

| Serviço          | Repositório  | Porta | Descrição                                              |
|------------------|--------------|-------|--------------------------------------------------------|
| **Core Service** | CarCore      | 8080  | Gestão de usuários, cadastro/edição de veículos, JWT   |
| **Sales Service**| CarStoreView | 8081  | Fluxo de venda, listagens, integração com pagamento    |

Cada serviço possui **banco de dados PostgreSQL segregado** e é implantado em instância EC2 separada usando **Docker Compose**, com imagens armazenadas no **Amazon ECR**.

```
┌──────────────────────────────────────────────────────┐
│                      AWS VPC                          │
│                                                       │
│  ┌─────────────────┐       ┌─────────────────┐        │
│  │  EC2 (Core)     │◄─────►│  EC2 (View)     │        │
│  │  CarCore :8080  │ HTTP  │  CarStoreView  :8081  │        │
│  │  + PostgreSQL   │       │  + PostgreSQL   │        │
│  └────────┬────────┘       └────────┬────────┘        │
│           │                         │                 │
│  ┌────────▼─────────────────────────▼────────┐        │
│  │          Internet Gateway / EIP            │        │
│  └───────────────────────────────────────────┘        │
└──────────────────────────────────────────────────────┘

Amazon ECR:  car-core  |  carstore-view
```

---

## 📦 Recursos Provisionados

| Recurso                  | Descrição                                              |
|--------------------------|--------------------------------------------------------|
| **VPC**                  | Rede isolada com subnets públicas e privadas           |
| **Internet Gateway**     | Acesso à internet para subnets públicas                |
| **Subnets públicas**     | 2 subnets em AZs distintas para EC2                   |
| **Subnets privadas**     | 2 subnets para recursos internos futuros               |
| **Security Groups**      | Regras de entrada (SSH + porta da app) para cada serviço|
| **EC2 — Core**           | Instância `t3.small` para o Core Service (CarCore)     |
| **EC2 — View**           | Instância `t3.small` para o Sales Service (CarStoreView)    |
| **Elastic IP (Core)**    | IP público estável para o Core Service                 |
| **Elastic IP (View)**    | IP público estável para o Sales Service                |
| **ECR — car-core**       | Repositório de imagem Docker do Core Service           |
| **ECR — carstore-view**  | Repositório de imagem Docker do Sales Service          |
| **IAM Role + Profile**   | Permissão para EC2 fazer pull de imagens no ECR        |

---

## 🚀 Como Usar

### Pré-requisitos

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.3.0
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html) configurado (`aws configure`)
- Par de chaves EC2 criado na região `us-east-2`

### 1. Criar o bucket S3 para o estado do Terraform (uma vez)

```bash
aws s3 mb s3://carstore-terraform-state --region us-east-2
aws s3api put-bucket-versioning \
  --bucket carstore-terraform-state \
  --versioning-configuration Status=Enabled
```

### 2. Inicializar o Terraform

```bash
cd infra
terraform init
```

### 3. Planejar as mudanças

```bash
terraform plan -var="key_pair_name=<NOME_DO_SEU_KEY_PAIR>"
```

### 4. Aplicar a infraestrutura

```bash
terraform apply -var="key_pair_name=<NOME_DO_SEU_KEY_PAIR>"
```

### 5. Ver os outputs

```bash
terraform output
```

Exemplo de output:
```
core_service_public_ip  = "18.x.x.x"
view_service_public_ip  = "3.x.x.x"
core_ecr_repository_url = "123456789012.dkr.ecr.us-east-2.amazonaws.com/car-core"
view_ecr_repository_url = "123456789012.dkr.ecr.us-east-2.amazonaws.com/carstore-view"
```

### 6. Destruir a infraestrutura

```bash
terraform destroy -var="key_pair_name=<NOME_DO_SEU_KEY_PAIR>"
```

---

## ⚙️ Variáveis

| Variável              | Padrão            | Descrição                            |
|-----------------------|-------------------|--------------------------------------|
| `region`              | `us-east-2`       | Região AWS                           |
| `project_name`        | `carstore`        | Prefixo dos recursos                 |
| `instance_type`       | `t3.small`        | Tipo da instância EC2                |
| `key_pair_name`       | `carstore-key`    | Nome do par de chaves EC2 (SSH)      |
| `core_app_port`       | `8080`            | Porta do Core Service                |
| `view_app_port`       | `8081`            | Porta do Sales Service               |
| `ecr_core_repo_name`  | `car-core`        | Nome do repositório ECR do Core      |
| `ecr_view_repo_name`  | `carstore-view`   | Nome do repositório ECR do View      |
| `docker_network_name` | `carstore_net`    | Nome da rede Docker compartilhada    |
| `allowed_ssh_cidr`    | `0.0.0.0/0`       | CIDR permitido para SSH (restrinja em produção) |

---

## 🔄 CI/CD (GitHub Actions)

O workflow `.github/workflows/terraform.yml` executa automaticamente:

- **`terraform plan`** em pull requests para a branch `main`
- **`terraform apply`** em push/merge para a branch `main`

### Secrets necessários no repositório

| Secret                | Descrição                                  |
|-----------------------|--------------------------------------------|
| `AWS_ACCESS_KEY_ID`   | Access Key da conta AWS                    |
| `AWS_SECRET_ACCESS_KEY`| Secret Key da conta AWS                   |
| `AWS_REGION`          | Região AWS (padrão: `us-east-2`)           |
| `EC2_KEY_PAIR_NAME`   | Nome do par de chaves EC2 para SSH         |

```bash
gh secret set AWS_ACCESS_KEY_ID     --body "AKIA..."
gh secret set AWS_SECRET_ACCESS_KEY --body "..."
gh secret set AWS_REGION            --body "us-east-2"
gh secret set EC2_KEY_PAIR_NAME     --body "carstore-key"
```

---

## 📂 Estrutura do Repositório

```
.
├── .gitignore
├── README.md
├── .github/
│   └── workflows/
│       └── terraform.yml          # CI/CD Terraform
└── infra/
    ├── provider.tf                # AWS provider + backend S3
    ├── variables.tf               # Variáveis configuráveis
    ├── vpc.tf                     # VPC, subnets, internet gateway
    ├── security_groups.tf         # Security groups por serviço
    ├── ec2.tf                     # Instâncias EC2 + Elastic IPs
    ├── iam.tf                     # IAM role para pull do ECR
    ├── ecr.tf                     # Repositórios ECR
    └── outputs.tf                 # Outputs (IPs, URLs ECR)
```

---

## 👨‍💻 Autor

Leandro Shiniti Tacara
RM355388
Pós Tech FIAP — Turma SOAT7
