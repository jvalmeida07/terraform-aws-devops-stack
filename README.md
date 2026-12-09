# Terraform AWS DevOps Stack — IaC para DevOps Counter

[![CI - Validacao Terraform](https://github.com/jvalmeida07/terraform-aws-devops-stack/actions/workflows/terraform-ci.yml/badge.svg)](https://github.com/jvalmeida07/terraform-aws-devops-stack/actions/workflows/terraform-ci.yml)

Provisionamento 100% automatizado (**Infrastructure as Code**) na **AWS** usando **Terraform** para hospedar a stack full-stack e de observabilidade [docker-compose-counter](https://github.com/jvalmeida07/docker-compose-counter) (**Nginx + Flask/Gunicorn + Redis + Prometheus + Grafana**).

Este projeto representa a evolução de deploy manual (*ClickOps*) para **Infraestrutura como Código reproduzível, segura e compatível com o AWS Free Tier**.

---

## Arquitetura Provisionada

```text
Internet
   │
   ▼
[ Internet Gateway (IGW) ]
   │
   ▼ Route Table (0.0.0.0/0 -> IGW)
┌─────────────────────────────────────────────────────────────────┐
│ VPC Customizada (10.0.0.0/16)                                   │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ Subnet Pública (10.0.1.0/24)                                │ │
│ │ ┌─────────────────────────────────────────────────────────┐ │ │
│ │ │ Security Group (Menor Privilégio)                       │ │ │
│ │ │  • :80   TCP <- 0.0.0.0/0       (Nginx público)         │ │ │
│ │ │  • :3000 TCP <- Meu IP (/32)    (Grafana restrito)      │ │ │
│ │ │  • :22   TCP <- Meu IP (/32)    (SSH via chave ED25519) │ │ │
│ │ │  • :5000 / :6379 / :9090        (Bloqueadas)            │ │ │
│ │ └───────────────────────────┬─────────────────────────────┘ │ │
│ │                             ▼                               │ │
│ │ ┌─────────────────────────────────────────────────────────┐ │ │
│ │ │ EC2 t3.micro (Ubuntu 24.04 LTS + EBS gp3 criptografado) │ │ │
│ │ │  Bootstrap automático via user_data (cloud-init):       │ │ │
│ │ │  1. Cria 1 GB de Swap                                   │ │ │
│ │ │  2. Instala Docker Engine + Docker Compose v2 + Git     │ │ │
│ │ │  3. Clona jvalmeida07/docker-compose-counter            │ │ │
│ │ │  4. Gera .env protegido (chmod 600)                     │ │ │
│ │ │  5. Sobe Nginx + Flask + Redis + Prometheus + Grafana   │ │ │
│ │ └─────────────────────────────────────────────────────────┘ │ │
│ └─────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
```

---

## Boas Práticas de DevOps e Segurança Aplicadas

- **Rede AWS do zero (custo $0):** VPC dedicada, Subnet Pública, Internet Gateway e Route Table sem uso de recursos pagos fora do Free Tier (como NAT Gateway).
- **Segurança de menor privilégio:** regras criadas separadamente com `aws_vpc_security_group_ingress_rule` e `for_each`, restringindo SSH (`22`) e Grafana (`3000`) apenas aos CIDRs configurados em `terraform.tfvars`.
- **Hardening da EC2:** IMDSv2 obrigatório (`http_tokens = "required"`), disco raiz EBS `gp3` criptografado (`encrypted = true`) com remoção automática no destroy (`delete_on_termination = true`).
- **AMI dinâmica:** busca automática da imagem oficial mais recente do **Ubuntu 24.04 LTS** direto da Canonical (`owners = ["099720109477"]`), sem IDs hardcoded.
- **Gestão segura de segredos e estado:** `grafana_password` marcada com `sensitive = true`, validações de entrada (`validation`), `.gitignore` bloqueando `*.tfstate`, `*.tfvars`, `.env` e chaves privadas, e `.terraform.lock.hcl` versionado para reprodutibilidade.
- **Padronização de tags:** `default_tags` no provider AWS aplicando `Environment`, `Project` e `ManagedBy = "Terraform"` em todos os recursos.
- **Integração com CD:** a aplicação é clonada em `/home/ubuntu/docker-compose-counter`, mantendo compatibilidade direta com o pipeline de CD do repositório da aplicação.

---

## Estrutura do Projeto

```text
terraform-aws-devops-stack/
├── scripts/
│   └── user_data.sh.tftpl     # Template de bootstrap (Swap + Docker + App)
├── .gitignore                 # Bloqueia tfstate, tfvars reais, chaves e .env
├── .terraform.lock.hcl        # Lockfile de versão/hash do provider AWS
├── compute.tf                 # Data source Ubuntu 24.04, Key Pair e EC2
├── network.tf                 # VPC, Subnet Pública, IGW e Route Table
├── outputs.tf                 # URLs da App, Healthcheck, Grafana e comando SSH
├── providers.tf               # Versão do Terraform, provider AWS e default_tags
├── security.tf                # Security Group e regras de entrada/saída
├── terraform.tfvars.example   # Modelo seguro de variáveis (sem segredos)
├── variables.tf               # Variáveis tipadas com validações e sensitive
└── README.md
```

---

## Pré-requisitos

- [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.5.0`
- [AWS CLI v2](https://aws.amazon.com/cli/) autenticada (`aws sts get-caller-identity`)
- Par de chaves SSH local (ex.: `ssh-keygen -t ed25519 -C "terraform-aws"`)

---

## Como Executar (Windows PowerShell)

1. **Clone o repositório e crie seu arquivo local de variáveis:**

   ```powershell
   git clone https://github.com/jvalmeida07/terraform-aws-devops-stack.git
   cd terraform-aws-devops-stack
   Copy-Item terraform.tfvars.example terraform.tfvars
   ```

2. **Descubra seu IP público e edite o `terraform.tfvars`:**

   ```powershell
   (Invoke-RestMethod https://checkip.amazonaws.com).Trim()
   ```

   Preencha `allowed_ssh_cidrs`, `allowed_grafana_cidrs` (formato `["SEU_IP/32"]`) e `grafana_password` (mínimo 8 caracteres).

3. **Inicialize, valide e visualize o plano:**

   ```powershell
   terraform init
   terraform fmt -check
   terraform validate
   terraform plan
   ```

4. **Provisione os recursos na AWS:**

   ```powershell
   terraform apply
   ```

5. **Consulte as URLs geradas:**

   ```powershell
   terraform output
   ```

   > Aguarde ~2–3 minutos após o `apply` para o `user_data` finalizar o build e subir os 5 containers. Você pode acompanhar ao vivo via SSH com `tail -f /var/log/cloud-init-output.log`.

---

## Limpeza de Recursos (Destruição Completa)

Para remover todos os 12 recursos provisionados e evitar custos inesperados:

```powershell
terraform destroy
```