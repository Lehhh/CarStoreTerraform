# ☁️ CarStore Infra (Terraform)

Este repositório contém a infraestrutura como código da solução **CarStore** para a **Fase 5**, utilizando **Terraform** e priorizando serviços gerenciados da AWS.

---

## 📦 O que este projeto provisiona

- **VPC** com subnets públicas e privadas
- **NAT Gateway**
- **Application Load Balancer**
- **Amazon ECR** para as imagens dos serviços
- **Amazon RDS PostgreSQL** com duas bases/instâncias lógicas separadas para Core e View
- **Amazon ECS com Fargate**
- **1 cluster ECS**
- **2 services ECS**
    - `car-core`
    - `car-view`

---

## 🏗️ Arquitetura provisionada

### Componentes principais
- **ALB**
    - rota `/api/*` para o Core Service
    - rota padrão para o Sales Service
- **ECS Fargate**
    - execução dos containers sem gerenciar EC2
- **RDS PostgreSQL**
    - persistência segregada por domínio
- **ECR**
    - armazenamento das imagens
- **VPC**
    - isolamento de rede
- **Terraform**
    - provisionamento reproduzível e versionado

---

## ✅ Por que essa arquitetura atende a Fase 5

O trabalho pede priorização de serviços **serverless e/ou gerenciáveis**, além de uso de serviços de segurança em nuvem.

Esta solução atende porque:

- usa **ECS com Fargate** em vez de EC2;
- usa **Amazon Cognito** para autenticação;
- usa **RDS** como banco gerenciado;
- usa **ALB** para exposição e roteamento;
- usa **Terraform** para padronização e rastreabilidade da infraestrutura.

---

## ▶️ Como usar

### Pré-requisitos
- Terraform instalado
- AWS CLI configurado
- credenciais com permissão para criar recursos na AWS

### Comandos básicos

```bash
terraform init
terraform plan
terraform apply
```

### Destruir ambiente

```bash
terraform destroy
```

---

## 📁 Estrutura esperada

```text
modules/
  vpc/
  alb/
  ecr/
  rds/
  ecs/
main.tf
variables.tf
outputs.tf
terraform.tfvars
```

---

## 🔐 Segurança

A infraestrutura foi desenhada com foco em:

- isolamento de rede;
- separação entre camadas pública e privada;
- bancos fora da camada pública;
- execução dos serviços em ambiente gerenciado;
- autenticação centralizada com Cognito;
- menor dependência de servidores administrados manualmente.

---

## 🔄 Integração com CI/CD

O repositório de infraestrutura pode ser usado em conjunto com os pipelines dos microsserviços para:

- publicar imagens no ECR;
- atualizar serviços ECS;
- manter consistência entre ambiente e aplicação.

---

## 📚 Tecnologias

- Terraform
- AWS VPC
- AWS ALB
- AWS ECR
- AWS ECS Fargate
- AWS RDS PostgreSQL
- Amazon Cognito

---

## 👨‍💻 Autor

Leandro Shiniti Tacara  
RM355388  
Pós Tech FIAP — Turma SOAT7
