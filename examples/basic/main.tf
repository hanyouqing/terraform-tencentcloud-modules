# Basic Stack Example
#
# Minimal production-shaped baseline: VPC + SG + MySQL + Redis + Monitor.
# Prefer this for smoke tests and small environments.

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
  type    = string
  default = "ap-guangzhou-3"
}

variable "admin_cidr" {
  type        = string
  description = "Admin CIDR for SSH (optional bastion path)"
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "redis_password" {
  type      = string
  sensitive = true
}

module "vpc" {
  source = "../../vpc"

  vpc_name   = "basic-vpc"
  cidr_block = "10.40.0.0/16"

  public_subnets = {
    public-a = {
      name              = "basic-public-a"
      cidr_block        = "10.40.0.0/24"
      availability_zone = var.availability_zone
    }
  }

  private_subnets = {
    private-a = {
      name              = "basic-private-a"
      cidr_block        = "10.40.10.0/24"
      availability_zone = var.availability_zone
    }
  }

  create_nat_gateway = false
  project            = "examples"
  environment        = "basic"
}

module "db_sg" {
  source = "../../security-group"

  name        = "basic-db-sg"
  description = "MySQL / Redis"
  project     = "examples"
  environment = "basic"

  ingress_rules = [
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "3306"
      cidr_block  = "10.40.0.0/16"
      description = "MySQL from VPC"
    },
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "6379"
      cidr_block  = "10.40.0.0/16"
      description = "Redis from VPC"
    }
  ]
}

module "mysql" {
  source = "../../mysql"

  instance_name     = "basic-mysql"
  availability_zone = var.availability_zone
  vpc_id            = module.vpc.vpc_id
  subnet_id         = module.vpc.private_subnet_ids["private-a"]
  security_groups   = [module.db_sg.security_group_id]
  root_password     = var.db_password
  slave_deploy_mode = 0
  destroy_protect   = "off"
  mem_size          = 4000
  volume_size       = 100
  project           = "examples"
  environment       = "basic"
}

module "redis" {
  source = "../../redis"

  name              = "basic-redis"
  availability_zone = var.availability_zone
  vpc_id            = module.vpc.vpc_id
  subnet_id         = module.vpc.private_subnet_ids["private-a"]
  security_groups   = [module.db_sg.security_group_id]
  password          = var.redis_password
  mem_size          = 1024
  project           = "examples"
  environment       = "basic"
}

module "monitor" {
  source = "../../monitor"

  alarm_policies = {
    cvm-cpu = {
      policy_name = "basic-cvm-cpu"
      namespace   = "cvm_device"
      conditions = [{
        metric_name = "CpuUsage"
        operator    = "gt"
        value       = "80"
      }]
    }
  }

  project     = "examples"
  environment = "basic"
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "mysql_id" {
  value = module.mysql.instance_id
}

output "redis_id" {
  value = module.redis.instance_id
}
