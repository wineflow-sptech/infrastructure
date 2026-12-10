terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
    external = {
      source  = "hashicorp/external"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

locals {
  environment = "prod"
  buckets     = toset(["bronze", "silver", "gold"])
}

# -- VPC padrao ----------------------------------------------------------------
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# -- AMI Ubuntu Server 22.04 ---------------------------------------------------
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# -- Key pair SSH (criado manualmente por cada usuario na AWS; informe o nome) --
variable "key_name" {
  description = "Nome do key pair SSH ja existente na AWS (criado manualmente por cada usuario). Deixe vazio para subir sem acesso SSH."
  type        = string
  default     = ""
}

# -- Token do LocalStack (opcional; container sobe sem ele, so sem features Pro) --
variable "localstack_auth_token" {
  description = "LOCALSTACK_AUTH_TOKEN usado pelo container localstack-lab (scripts/kali-setup.sh)."
  type        = string
  default     = ""
  sensitive   = true
}

# -- EC2 -----------------------------------------------------------------------
# Adocao de recursos orfaos (achados por nome/tag, de uma tentativa anterior
# que ficou fora do state) via `import` block, que so roda quando o endereco
# ainda nao esta no state - diferente de um `count` condicionado a uma
# consulta ao vivo, nao oscila entre criar/destruir a cada apply.
data "aws_security_groups" "existing_kali_sg" {
  filter {
    name   = "group-name"
    values = ["wineflow-sg-kali-${local.environment}"]
  }

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  lifecycle {
    postcondition {
      condition     = length(self.ids) <= 1
      error_message = "Mais de um security group com o nome wineflow-sg-kali-${local.environment} (${join(", ", self.ids)}). Remova os duplicados manualmente antes de rodar o deploy de novo."
    }
  }
}

data "aws_instances" "existing_kali" {
  instance_tags = {
    Name = "wineflow-ec2-kali-${local.environment}"
  }

  instance_state_names = ["pending", "running", "stopping", "stopped"]

  lifecycle {
    postcondition {
      condition     = length(self.ids) <= 1
      error_message = "Mais de uma instancia EC2 com a tag Name=wineflow-ec2-kali-${local.environment} (${join(", ", self.ids)}). Termine as duplicadas manualmente antes de rodar o deploy de novo."
    }
  }
}

import {
  for_each = length(data.aws_security_groups.existing_kali_sg.ids) > 0 ? { one = data.aws_security_groups.existing_kali_sg.ids[0] } : {}
  to       = module.ec2.aws_security_group.this
  id       = each.value
}

import {
  for_each = length(data.aws_instances.existing_kali.ids) > 0 ? { one = data.aws_instances.existing_kali.ids[0] } : {}
  to       = module.ec2.aws_instance.this
  id       = each.value
}

module "ec2" {
  source = "./modules/ec2"

  environment          = local.environment
  instance_name        = "kali"
  ami_id               = data.aws_ami.ubuntu.id
  instance_type        = "t3.medium"
  root_volume_size     = 30
  vpc_id               = data.aws_vpc.default.id
  subnet_id            = sort(data.aws_subnets.default.ids)[0]
  key_name             = var.key_name
  ingress_ports        = [22, 6901]
  iam_instance_profile = "LabInstanceProfile"
  user_data = templatefile("${path.module}/scripts/kali-setup.sh", {
    localstack_auth_token = var.localstack_auth_token
  })
}

# -- EC2 do painel DevSecOps (Grafana) -----------------------------------------
variable "grafana_allowed_cidrs" {
  description = "CIDRs que podem acessar o Grafana (3000) e o SSH da EC2 grafana. Vazio = nenhum acesso de entrada."
  type        = list(string)
  default     = []
}

variable "grafana_git_ref" {
  description = "Branch do repositorio que a EC2 grafana baixa no primeiro boot."
  type        = string
  default     = "feat/adiciona-painel-sec-ops" # trocar para "main" depois do merge
}

data "aws_security_groups" "existing_grafana_sg" {
  filter {
    name   = "group-name"
    values = ["wineflow-sg-grafana-${local.environment}"]
  }

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  lifecycle {
    postcondition {
      condition     = length(self.ids) <= 1
      error_message = "Mais de um security group com o nome wineflow-sg-grafana-${local.environment} (${join(", ", self.ids)}). Remova os duplicados manualmente antes de rodar o deploy de novo."
    }
  }
}

data "aws_instances" "existing_grafana" {
  instance_tags = {
    Name = "wineflow-ec2-grafana-${local.environment}"
  }

  instance_state_names = ["pending", "running", "stopping", "stopped"]

  lifecycle {
    postcondition {
      condition     = length(self.ids) <= 1
      error_message = "Mais de uma instancia EC2 com a tag Name=wineflow-ec2-grafana-${local.environment} (${join(", ", self.ids)}). Termine as duplicadas manualmente antes de rodar o deploy de novo."
    }
  }
}

import {
  for_each = length(data.aws_security_groups.existing_grafana_sg.ids) > 0 ? { one = data.aws_security_groups.existing_grafana_sg.ids[0] } : {}
  to       = module.grafana.aws_security_group.this
  id       = each.value
}

import {
  for_each = length(data.aws_instances.existing_grafana.ids) > 0 ? { one = data.aws_instances.existing_grafana.ids[0] } : {}
  to       = module.grafana.aws_instance.this
  id       = each.value
}

module "grafana" {
  source = "./modules/ec2"

  environment      = local.environment
  instance_name    = "grafana"
  ami_id           = data.aws_ami.ubuntu.id
  instance_type    = "t3.small"
  root_volume_size = 20
  vpc_id           = data.aws_vpc.default.id
  subnet_id        = sort(data.aws_subnets.default.ids)[0]
  key_name         = var.key_name
  # Sem CIDR informado a instancia nao aceita nenhuma conexao de entrada.
  ingress_ports       = length(var.grafana_allowed_cidrs) > 0 ? [22, 3000] : []
  allowed_cidr_blocks = var.grafana_allowed_cidrs
  user_data = templatefile("${path.module}/scripts/grafana-setup.sh", {
    repo_url = "https://github.com/wineflow-sptech/infrastructure.git"
    git_ref  = var.grafana_git_ref
  })
}

# -- Buckets S3 (sufixo aleatorio gerado pela AWS via bucket_prefix) -------------
module "s3" {
  for_each = local.buckets
  source   = "./modules/s3"

  environment = local.environment
  bucket_name = "wineflow-${each.key}"
}

output "kali_public_ip" {
  value = module.ec2.public_ip
}

output "bucket_names" {
  value = { for k, m in module.s3 : k => m.bucket_id }
}

output "grafana_url" {
  value = "http://${module.grafana.public_ip}:3000"
}
