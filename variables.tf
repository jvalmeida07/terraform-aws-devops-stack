variable "aws_region" {
  description = "Região AWS onde a infraestrutura será criada"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Ambiente de deploy (dev, staging ou prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment deve ser dev, staging ou prod."
  }
}

variable "app_name" {
  description = "Nome base do projeto usado nas tags e nomes de recursos AWS"
  type        = string
  default     = "devops-counter"
}

variable "vpc_cidr" {
  description = "Bloco CIDR da VPC principal"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr deve ser um bloco CIDR IPv4 válido (ex.: 10.0.0.0/16)."
  }
}

variable "public_subnet_cidr" {
  description = "Bloco CIDR da subnet pública dentro da VPC"
  type        = string
  default     = "10.0.1.0/24"

  validation {
    condition     = can(cidrnetmask(var.public_subnet_cidr))
    error_message = "public_subnet_cidr deve ser um bloco CIDR IPv4 válido (ex.: 10.0.1.0/24)."
  }
}

variable "instance_type" {
  description = "Tipo da instância EC2 (t3.micro é compatível com Free Tier)"
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Tamanho do disco EBS raiz (gp3) em GB"
  type        = number
  default     = 20

  validation {
    condition     = var.root_volume_size >= 8 && var.root_volume_size <= 30
    error_message = "root_volume_size deve ficar entre 8 e 30 GB (limite do Free Tier EBS)."
  }
}

variable "ssh_public_key_path" {
  description = "Caminho local da chave pública SSH (.pub) para cadastrar o Key Pair na AWS"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "allowed_ssh_cidrs" {
  description = "Lista de CIDRs autorizados a acessar SSH (porta 22). Ex.: [\"203.0.113.10/32\"]"
  type        = list(string)

  validation {
    condition     = length(var.allowed_ssh_cidrs) > 0 && alltrue([for cidr in var.allowed_ssh_cidrs : can(cidrnetmask(cidr))])
    error_message = "Informe ao menos um CIDR IPv4 válido em allowed_ssh_cidrs (ex.: [\"SEU_IP/32\"])."
  }
}

variable "allowed_grafana_cidrs" {
  description = "Lista de CIDRs autorizados a acessar o Grafana (porta 3000). Ex.: [\"203.0.113.10/32\"]"
  type        = list(string)

  validation {
    condition     = length(var.allowed_grafana_cidrs) > 0 && alltrue([for cidr in var.allowed_grafana_cidrs : can(cidrnetmask(cidr))])
    error_message = "Informe ao menos um CIDR IPv4 válido em allowed_grafana_cidrs (ex.: [\"SEU_IP/32\"])."
  }
}

variable "app_repo_url" {
  description = "URL do repositório Git da aplicação Docker Compose"
  type        = string
  default     = "https://github.com/jvalmeida07/docker-compose-counter.git"
}

variable "grafana_user" {
  description = "Usuário administrador do Grafana"
  type        = string
  default     = "admin"
}

variable "grafana_password" {
  description = "Senha do administrador do Grafana (definir apenas no terraform.tfvars local)"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.grafana_password) >= 8
    error_message = "grafana_password deve ter pelo menos 8 caracteres."
  }
}