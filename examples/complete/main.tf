# Complete Enterprise Stack Example
#
# Production-oriented composition:
# VPC (multi-AZ + NAT) + SG + MySQL + PostgreSQL + Redis + ES + CKafka +
# APM + CLS + Monitor + COS + CAM + KMS
#
# Organization / multi-account: enable via landing-zone (management account).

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

variable "availability_zones" {
  type    = list(string)
  default = ["ap-guangzhou-3", "ap-guangzhou-4"]
}

variable "ckafka_zone_id" {
  type        = number
  description = "Numeric zone ID for CKafka (from availability zones API)"
}

variable "ckafka_zone_ids" {
  type        = list(number)
  description = "Multi-AZ zone IDs for CKafka"
}

variable "app_id" {
  type        = string
  description = "APPID for COS naming"
}

variable "admin_cidr" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "pg_password" {
  type      = string
  sensitive = true
}

variable "redis_password" {
  type      = string
  sensitive = true
}

variable "es_password" {
  type      = string
  sensitive = true
}

variable "key_ids" {
  type    = list(string)
  default = []
}

module "vpc" {
  source = "../../vpc"

  vpc_name   = "prod-vpc"
  cidr_block = "10.50.0.0/16"

  public_subnets = {
    public-a = {
      name              = "prod-public-a"
      cidr_block        = "10.50.0.0/24"
      availability_zone = var.availability_zones[0]
    }
    public-b = {
      name              = "prod-public-b"
      cidr_block        = "10.50.1.0/24"
      availability_zone = var.availability_zones[1]
    }
  }

  private_subnets = {
    private-a = {
      name              = "prod-private-a"
      cidr_block        = "10.50.10.0/24"
      availability_zone = var.availability_zones[0]
    }
    private-b = {
      name              = "prod-private-b"
      cidr_block        = "10.50.11.0/24"
      availability_zone = var.availability_zones[1]
    }
  }

  create_nat_gateway  = true
  nat_product_version = 2
  nat_eip_count       = 1
  nat_subnet_key      = "private-a"
  project             = "examples"
  environment         = "complete"
}

module "app_sg" {
  source = "../../security-group"

  name        = "prod-app-sg"
  description = "App tier"
  project     = "examples"
  environment = "complete"

  ingress_rules = [
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "80"
      cidr_block  = "10.50.0.0/16"
      description = "HTTP VPC"
    },
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "22"
      cidr_block  = var.admin_cidr
      description = "SSH admin"
    }
  ]
}

module "data_sg" {
  source = "../../security-group"

  name        = "prod-data-sg"
  description = "Data tier"
  project     = "examples"
  environment = "complete"

  ingress_rules = [
    {
      action             = "ACCEPT"
      protocol           = "TCP"
      port               = "3306"
      source_security_id = module.app_sg.security_group_id
      description        = "MySQL from app"
    },
    {
      action             = "ACCEPT"
      protocol           = "TCP"
      port               = "5432"
      source_security_id = module.app_sg.security_group_id
      description        = "PostgreSQL from app"
    },
    {
      action             = "ACCEPT"
      protocol           = "TCP"
      port               = "6379"
      source_security_id = module.app_sg.security_group_id
      description        = "Redis from app"
    },
    {
      action             = "ACCEPT"
      protocol           = "TCP"
      port               = "9200"
      source_security_id = module.app_sg.security_group_id
      description        = "ES from app"
    },
    {
      action             = "ACCEPT"
      protocol           = "TCP"
      port               = "9092"
      source_security_id = module.app_sg.security_group_id
      description        = "CKafka from app"
    }
  ]
}

module "mysql" {
  source = "../../mysql"

  instance_name     = "prod-mysql"
  availability_zone = var.availability_zones[0]
  first_slave_zone  = var.availability_zones[1]
  vpc_id            = module.vpc.vpc_id
  subnet_id         = module.vpc.private_subnet_ids["private-a"]
  security_groups   = [module.data_sg.security_group_id]
  root_password     = var.db_password
  slave_deploy_mode = 1
  destroy_protect   = "on"
  mem_size          = 8000
  volume_size       = 500
  project           = "examples"
  environment       = "complete"
}

module "postgresql" {
  source = "../../postgresql"

  name              = "prod-pg"
  availability_zone = var.availability_zones[0]
  vpc_id            = module.vpc.vpc_id
  subnet_id         = module.vpc.private_subnet_ids["private-a"]
  security_groups   = [module.data_sg.security_group_id]
  root_password     = var.pg_password
  cpu               = 4
  memory            = 8
  storage           = 200
  project           = "examples"
  environment       = "complete"
}

module "redis" {
  source = "../../redis"

  name               = "prod-redis"
  availability_zone  = var.availability_zones[0]
  vpc_id             = module.vpc.vpc_id
  subnet_id          = module.vpc.private_subnet_ids["private-a"]
  security_groups    = [module.data_sg.security_group_id]
  password           = var.redis_password
  mem_size           = 4096
  redis_replicas_num = 1
  project            = "examples"
  environment        = "complete"
}

module "elasticsearch" {
  source = "../../elasticsearch"

  instance_name       = "prod-es"
  availability_zone   = var.availability_zones[0]
  vpc_id              = module.vpc.vpc_id
  subnet_id           = module.vpc.private_subnet_ids["private-a"]
  password            = var.es_password
  license_type        = "basic"
  basic_security_type = 2
  acl_white_list      = ["10.50.0.0/16"]
  web_node = {
    node_num  = 1
    node_type = "ES.S1.MEDIUM4"
  }
  node_info_list = [{
    node_num  = 3
    node_type = "ES.S1.LARGE16"
    type      = "hotData"
    disk_size = 200
    disk_type = "CLOUD_SSD"
    encrypt   = true
  }]
  cos_backup = {
    is_auto_backup = true
    backup_time    = "02:00"
  }
  project     = "examples"
  environment = "complete"
}

module "ckafka" {
  source = "../../ckafka"

  instance_name      = "prod-ckafka"
  zone_id            = var.ckafka_zone_id
  zone_ids           = var.ckafka_zone_ids
  multi_zone_flag    = true
  vpc_id             = module.vpc.vpc_id
  subnet_id          = module.vpc.private_subnet_ids["private-a"]
  band_width         = 100
  disk_size          = 500
  disk_type          = "CLOUD_SSD"
  msg_retention_time = 4320
  topics = {
    orders = { partition_num = 12, replica_num = 3, retention = 10080 }
    audit  = { partition_num = 6, replica_num = 3, retention = 20160 }
  }
  project     = "examples"
  environment = "complete"
}

module "apm" {
  source = "../../apm"

  name           = "prod-apm"
  description    = "Production APM"
  trace_duration = 30
  project        = "examples"
  environment    = "complete"
}

module "cls" {
  source = "../../cls"

  logsets = {
    app = {
      logset_name = "prod-app"
    }
  }

  topics = {
    access = {
      logset_key      = "app"
      topic_name      = "access"
      partition_count = 2
      period          = 30
    }
  }

  project     = "examples"
  environment = "complete"
}

module "monitor" {
  source = "../../monitor"

  alarm_policies = {
    mysql-cpu = {
      policy_name = "prod-mysql-cpu"
      namespace   = "cdb_detail"
      conditions = [{
        metric_name     = "CpuUseRate"
        operator        = "gt"
        value           = "80"
        period          = 60
        continue_period = 5
      }]
    }
    redis-mem = {
      policy_name = "prod-redis-mem"
      namespace   = "redis_instance"
      conditions = [{
        metric_name = "MemUtil"
        operator    = "gt"
        value       = "85"
      }]
    }
  }

  project     = "examples"
  environment = "complete"
}

module "kms" {
  source = "../../kms"

  keys = {
    data = {
      alias       = "prod-data"
      description = "Data encryption key"
    }
  }

  project     = "examples"
  environment = "complete"
}

module "cos" {
  source = "../../cos"

  buckets = {
    logs = {
      bucket            = "prod-logs-${var.app_id}"
      acl               = "private"
      versioning_enable = true
    }
  }

  project     = "examples"
  environment = "complete"
}

module "cam" {
  source = "../../cam"

  roles = {
    app-cos = {
      description = "App assume role for COS"
      document = jsonencode({
        version = "2.0"
        statement = [{
          effect    = "allow"
          principal = { service = ["cvm.qcloud.com"] }
          action    = ["name/sts:AssumeRole"]
        }]
      })
      policy_names = ["QcloudCOSFullControl"]
    }
  }

  project     = "examples"
  environment = "complete"
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "mysql_id" {
  value = module.mysql.instance_id
}

output "postgresql_id" {
  value = module.postgresql.instance_id
}

output "redis_id" {
  value = module.redis.instance_id
}

output "elasticsearch_id" {
  value = module.elasticsearch.instance_id
}

output "ckafka_id" {
  value = module.ckafka.instance_id
}

output "apm_id" {
  value = module.apm.instance_id
}
