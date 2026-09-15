terraform {
  required_version = ">= 1.14.2"

  required_providers {
    tencentcloud = {
      source  = "tencentcloudstack/tencentcloud"
      version = "~> 1.83"
    }
  }
}

provider "tencentcloud" {
  region = var.region
}

variable "region" {
  type    = string
  default = "ap-guangzhou"
}

variable "availability_zone" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "root_password" {
  type      = string
  sensitive = true
}

variable "security_groups" {
  type    = list(string)
  default = []
}

module "postgresql" {
  source = "../.."

  name              = "prod-pg"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  root_password     = var.root_password
  security_groups   = var.security_groups
  db_major_version  = "15"
  engine_version    = "15.1"
  cpu               = 4
  memory            = 8
  storage           = 500
  project           = "examples"
  environment       = "complete"
}

output "instance_id" {
  value = module.postgresql.instance_id
}
