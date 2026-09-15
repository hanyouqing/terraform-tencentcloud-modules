#!/usr/bin/env python3
"""Scaffold postgresql, elasticsearch, ckafka, apm modules + examples."""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

VERSIONS = """terraform {
  required_version = ">= 1.14.2"

  required_providers {
    tencentcloud = {
      source  = "tencentcloudstack/tencentcloud"
      version = "~> 1.83"
    }
  }
}
"""

COMMON_VARS = """
variable "project" {
  type        = string
  description = "Project name for tagging"
  default     = "tencentcloud-modules"
}

variable "environment" {
  type        = string
  description = "Environment name for tagging"
  default     = "development"
}

variable "tags" {
  type        = map(string)
  description = "Additional tags"
  default     = {}
}
"""


def default_tags(module: str) -> str:
    return f'''locals {{
  default_tags = merge(
    {{
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/{module}"
      Project     = var.project
      Environment = var.environment
    }},
    var.tags
  )
}}
'''


def write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content.lstrip("\n") if content.startswith("\n") else content)
    print(f"wrote {path.relative_to(ROOT)}")


def ex_versions() -> str:
    return """terraform {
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
"""


def scaffold(name: str, readme: str, variables: str, main: str, outputs: str, basic: str, complete: str) -> None:
    base = ROOT / name
    write(base / "versions.tf", VERSIONS)
    write(base / "variables.tf", variables + COMMON_VARS)
    write(base / "main.tf", default_tags(name) + "\n" + main)
    write(base / "outputs.tf", outputs)
    write(base / "README.md", readme + "\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    write(base / "examples/basic/main.tf", ex_versions() + "\n" + basic)
    write(base / "examples/basic/README.md", f"# Basic {name} example\n")
    write(base / "examples/complete/main.tf", ex_versions() + "\n" + complete)
    write(base / "examples/complete/README.md", f"# Complete {name} example\n")


def postgresql() -> None:
    scaffold(
        "postgresql",
        "# PostgreSQL Module\n\nTencentDB for PostgreSQL (RDS family) with private networking defaults.",
        '''
variable "name" {
  type        = string
  description = "PostgreSQL instance name"
}

variable "availability_zone" {
  type        = string
  description = "Availability zone"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "root_user" {
  type        = string
  description = "Root username"
  default     = "root123"
}

variable "root_password" {
  type        = string
  description = "Root password"
  sensitive   = true
}

variable "db_major_version" {
  type        = string
  description = "Major version: 10-16"
  default     = "15"
}

variable "engine_version" {
  type        = string
  description = "Engine version e.g. 15.1"
  default     = "15.1"
}

variable "charset" {
  type        = string
  description = "Character set"
  default     = "UTF8"
}

variable "cpu" {
  type        = number
  description = "CPU cores"
  default     = 2
}

variable "memory" {
  type        = number
  description = "Memory in GB"
  default     = 4
}

variable "storage" {
  type        = number
  description = "Storage in GB"
  default     = 100
}

variable "charge_type" {
  type        = string
  description = "POSTPAID_BY_HOUR or PREPAID"
  default     = "POSTPAID_BY_HOUR"
}

variable "security_groups" {
  type        = list(string)
  description = "Security group IDs"
  default     = []
}

variable "project_id" {
  type        = number
  description = "Tencent Cloud project ID"
  default     = 0
}
''',
        '''
resource "tencentcloud_postgresql_instance" "this" {
  name              = var.name
  availability_zone = var.availability_zone
  charge_type       = var.charge_type
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  db_major_version  = var.db_major_version
  engine_version    = var.engine_version
  root_user         = var.root_user
  root_password     = var.root_password
  charset           = var.charset
  project_id        = var.project_id
  cpu               = var.cpu
  memory            = var.memory
  storage           = var.storage
  security_groups   = length(var.security_groups) > 0 ? var.security_groups : null
  tags              = local.default_tags

  timeouts {
    create = "60m"
    update = "60m"
  }
}
''',
        '''
output "instance_id" {
  description = "PostgreSQL instance ID"
  value       = tencentcloud_postgresql_instance.this.id
}

output "private_access_ip" {
  description = "Private IP"
  value       = try(tencentcloud_postgresql_instance.this.private_access_ip, null)
}

output "private_access_port" {
  description = "Private port"
  value       = try(tencentcloud_postgresql_instance.this.private_access_port, null)
}
''',
        '''
variable "availability_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "root_password" { type = string; sensitive = true }

module "postgresql" {
  source = "../.."

  name              = "basic-pg"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  root_password     = var.root_password
  cpu               = 1
  memory            = 2
  storage           = 50
  project           = "examples"
  environment       = "basic"
}

output "instance_id" { value = module.postgresql.instance_id }
''',
        '''
variable "availability_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "root_password" { type = string; sensitive = true }
variable "security_groups" { type = list(string); default = [] }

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

output "instance_id" { value = module.postgresql.instance_id }
''',
    )


def elasticsearch() -> None:
    scaffold(
        "elasticsearch",
        "# Elasticsearch Module\n\nTencent Cloud ES (search / logging analytics) with ACL and COS backup options.",
        '''
variable "instance_name" {
  type        = string
  description = "ES instance name"
}

variable "availability_zone" {
  type        = string
  description = "Availability zone"
}

variable "elasticsearch_version" {
  type        = string
  description = "Elasticsearch version"
  default     = "7.10.1"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "password" {
  type        = string
  description = "ES password"
  sensitive   = true
}

variable "license_type" {
  type        = string
  description = "oss / basic / platinum"
  default     = "basic"
}

variable "basic_security_type" {
  type        = number
  description = "1 disable / 2 enable X-Pack auth (basic license)"
  default     = 2
}

variable "node_info_list" {
  type = list(object({
    node_num  = number
    node_type = string
    type      = optional(string, "hotData")
    disk_size = optional(number)
    disk_type = optional(string)
    encrypt   = optional(bool, false)
  }))
  description = "ES node groups"
  default = [{
    node_num  = 2
    node_type = "ES.S1.MEDIUM8"
    type      = "hotData"
    encrypt   = false
  }]
}

variable "web_node" {
  type = object({
    node_num  = number
    node_type = string
  })
  description = "Optional Kibana/web node"
  default     = null
}

variable "acl_white_list" {
  type        = list(string)
  description = "ES ACL white list"
  default     = []
}

variable "cos_backup" {
  type = object({
    is_auto_backup = bool
    backup_time    = string
  })
  description = "Optional COS auto backup"
  default     = null
}

variable "charge_type" {
  type        = string
  description = "POSTPAID_BY_HOUR or PREPAID"
  default     = "POSTPAID_BY_HOUR"
}
''',
        '''
resource "tencentcloud_elasticsearch_instance" "this" {
  instance_name       = var.instance_name
  availability_zone   = var.availability_zone
  version             = var.elasticsearch_version
  vpc_id              = var.vpc_id
  subnet_id           = var.subnet_id
  password            = var.password
  license_type        = var.license_type
  basic_security_type = var.basic_security_type
  charge_type         = var.charge_type
  tags                = local.default_tags

  dynamic "node_info_list" {
    for_each = var.node_info_list
    content {
      node_num  = node_info_list.value.node_num
      node_type = node_info_list.value.node_type
      type      = node_info_list.value.type
      disk_size = node_info_list.value.disk_size
      disk_type = node_info_list.value.disk_type
      encrypt   = node_info_list.value.encrypt
    }
  }

  dynamic "web_node_type_info" {
    for_each = var.web_node != null ? [var.web_node] : []
    content {
      node_num  = web_node_type_info.value.node_num
      node_type = web_node_type_info.value.node_type
    }
  }

  dynamic "es_acl" {
    for_each = length(var.acl_white_list) > 0 ? [1] : []
    content {
      white_list = var.acl_white_list
    }
  }

  dynamic "cos_backup" {
    for_each = var.cos_backup != null ? [var.cos_backup] : []
    content {
      is_auto_backup = cos_backup.value.is_auto_backup
      backup_time    = cos_backup.value.backup_time
    }
  }
}
''',
        '''
output "instance_id" {
  description = "ES instance ID"
  value       = tencentcloud_elasticsearch_instance.this.id
}

output "elasticsearch_vip" {
  description = "ES VIP"
  value       = tencentcloud_elasticsearch_instance.this.elasticsearch_vip
}

output "elasticsearch_port" {
  description = "ES port"
  value       = tencentcloud_elasticsearch_instance.this.elasticsearch_port
}

output "kibana_url" {
  description = "Kibana URL"
  value       = try(tencentcloud_elasticsearch_instance.this.kibana_url, null)
}
''',
        '''
variable "availability_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "password" { type = string; sensitive = true }

module "elasticsearch" {
  source = "../.."

  instance_name     = "basic-es"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  password          = var.password
  project           = "examples"
  environment       = "basic"
}

output "instance_id" { value = module.elasticsearch.instance_id }
''',
        '''
variable "availability_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "password" { type = string; sensitive = true }
variable "acl_white_list" { type = list(string); default = ["10.0.0.0/8"] }

module "elasticsearch" {
  source = "../.."

  instance_name     = "prod-es"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  password          = var.password
  license_type      = "basic"
  basic_security_type = 2
  acl_white_list    = var.acl_white_list
  web_node = {
    node_num  = 1
    node_type = "ES.S1.MEDIUM4"
  }
  node_info_list = [
    {
      node_num  = 3
      node_type = "ES.S1.LARGE16"
      type      = "hotData"
      disk_size = 200
      disk_type = "CLOUD_SSD"
      encrypt   = true
    }
  ]
  cos_backup = {
    is_auto_backup = true
    backup_time    = "02:00"
  }
  project     = "examples"
  environment = "complete"
}

output "instance_id" { value = module.elasticsearch.instance_id }
output "kibana_url" { value = module.elasticsearch.kibana_url }
''',
    )


def ckafka() -> None:
    scaffold(
        "ckafka",
        "# CKafka Module\n\nTencent Cloud CKafka instance + topics for enterprise messaging.",
        '''
variable "instance_name" {
  type        = string
  description = "CKafka instance name"
}

variable "zone_id" {
  type        = number
  description = "Primary zone ID (numeric)"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "kafka_version" {
  type        = string
  description = "Kafka version"
  default     = "2.8.1"
}

variable "band_width" {
  type        = number
  description = "Bandwidth (MB/s)"
  default     = 40
}

variable "disk_size" {
  type        = number
  description = "Disk size GB"
  default     = 200
}

variable "disk_type" {
  type        = string
  description = "Disk type"
  default     = "CLOUD_BASIC"
}

variable "partition" {
  type        = number
  description = "Max partitions"
  default     = 400
}

variable "msg_retention_time" {
  type        = number
  description = "Message retention minutes"
  default     = 1440
}

variable "specifications_type" {
  type        = string
  description = "profession or premium"
  default     = "profession"
}

variable "instance_type" {
  type        = number
  description = "Instance type code"
  default     = 1
}

variable "period" {
  type        = number
  description = "Prepaid period months (when applicable)"
  default     = 1
}

variable "renew_flag" {
  type        = number
  description = "Renew flag"
  default     = 0
}

variable "multi_zone_flag" {
  type        = bool
  description = "Enable multi-AZ"
  default     = false
}

variable "zone_ids" {
  type        = list(number)
  description = "Zone IDs when multi_zone_flag is true"
  default     = []
}

variable "config" {
  type = object({
    auto_create_topic_enable   = optional(bool, true)
    default_num_partitions     = optional(number, 3)
    default_replication_factor = optional(number, 3)
  })
  description = "Instance config"
  default = {
    auto_create_topic_enable   = true
    default_num_partitions     = 3
    default_replication_factor = 3
  }
}

variable "topics" {
  type = map(object({
    partition_num        = optional(number, 3)
    replica_num          = optional(number, 2)
    note                 = optional(string, null)
    enable_white_list    = optional(bool, false)
    ip_white_list        = optional(list(string), [])
    clean_up_policy      = optional(string, "delete")
    sync_replica_min_num = optional(number, null)
    retention            = optional(number, null)
  }))
  description = "Map of topics to create"
  default     = {}
}
''',
        '''
resource "tencentcloud_ckafka_instance" "this" {
  instance_name       = var.instance_name
  zone_id             = var.zone_id
  vpc_id              = var.vpc_id
  subnet_id           = var.subnet_id
  kafka_version       = var.kafka_version
  band_width          = var.band_width
  disk_size           = var.disk_size
  disk_type           = var.disk_type
  partition           = var.partition
  msg_retention_time  = var.msg_retention_time
  specifications_type = var.specifications_type
  instance_type       = var.instance_type
  period              = var.period
  renew_flag          = var.renew_flag
  multi_zone_flag     = var.multi_zone_flag
  zone_ids            = var.multi_zone_flag ? var.zone_ids : null
  dynamic "tags" {
    for_each = local.default_tags
    content {
      key   = tags.key
      value = tags.value
    }
  }

  config {
    auto_create_topic_enable   = var.config.auto_create_topic_enable
    default_num_partitions     = var.config.default_num_partitions
    default_replication_factor = var.config.default_replication_factor
  }
}

resource "tencentcloud_ckafka_topic" "this" {
  for_each = var.topics

  instance_id          = tencentcloud_ckafka_instance.this.id
  topic_name           = each.key
  partition_num        = each.value.partition_num
  replica_num          = each.value.replica_num
  note                 = each.value.note
  enable_white_list    = each.value.enable_white_list
  ip_white_list        = length(each.value.ip_white_list) > 0 ? each.value.ip_white_list : null
  clean_up_policy      = each.value.clean_up_policy
  sync_replica_min_num = each.value.sync_replica_min_num
  retention            = each.value.retention
}
''',
        '''
output "instance_id" {
  description = "CKafka instance ID"
  value       = tencentcloud_ckafka_instance.this.id
}

output "topic_ids" {
  description = "Map of topic names to IDs"
  value       = { for k, v in tencentcloud_ckafka_topic.this : k => v.id }
}
''',
        '''
variable "zone_id" { type = number }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }

module "ckafka" {
  source = "../.."

  instance_name = "basic-ckafka"
  zone_id       = var.zone_id
  vpc_id        = var.vpc_id
  subnet_id     = var.subnet_id
  topics = {
    events = {
      partition_num = 3
      replica_num   = 2
    }
  }
  project     = "examples"
  environment = "basic"
}

output "instance_id" { value = module.ckafka.instance_id }
''',
        '''
variable "zone_id" { type = number }
variable "zone_ids" { type = list(number) }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }

module "ckafka" {
  source = "../.."

  instance_name   = "prod-ckafka"
  zone_id         = var.zone_id
  zone_ids        = var.zone_ids
  multi_zone_flag = true
  vpc_id          = var.vpc_id
  subnet_id       = var.subnet_id
  band_width      = 100
  disk_size       = 500
  disk_type       = "CLOUD_SSD"
  msg_retention_time = 4320
  topics = {
    orders = {
      partition_num = 12
      replica_num   = 3
      retention     = 10080
    }
    audit = {
      partition_num = 6
      replica_num   = 3
      retention     = 20160
    }
  }
  project     = "examples"
  environment = "complete"
}

output "instance_id" { value = module.ckafka.instance_id }
output "topic_ids" { value = module.ckafka.topic_ids }
''',
    )


def apm() -> None:
    scaffold(
        "apm",
        "# APM Module\n\nApplication Performance Monitoring (trace / span) business systems.",
        '''
variable "name" {
  type        = string
  description = "APM business system name"
}

variable "description" {
  type        = string
  description = "Description"
  default     = "Managed by Terraform"
}

variable "trace_duration" {
  type        = number
  description = "Trace retention days"
  default     = 15
}

variable "span_daily_counters" {
  type        = number
  description = "Daily span quota (0 = unlimited / default)"
  default     = 0
}

variable "pay_mode" {
  type        = number
  description = "0 pay-as-you-go, 1 prepaid (whitelist)"
  default     = null
}
''',
        '''
resource "tencentcloud_apm_instance" "this" {
  name                = var.name
  description         = var.description
  trace_duration      = var.trace_duration
  span_daily_counters = var.span_daily_counters
  pay_mode            = var.pay_mode
  tags                = local.default_tags
}
''',
        '''
output "instance_id" {
  description = "APM instance ID"
  value       = tencentcloud_apm_instance.this.id
}
''',
        '''
module "apm" {
  source = "../.."

  name          = "basic-apm"
  description   = "Basic APM"
  project       = "examples"
  environment   = "basic"
}

output "instance_id" { value = module.apm.instance_id }
''',
        '''
module "apm" {
  source = "../.."

  name                = "prod-apm"
  description         = "Production APM business system"
  trace_duration      = 30
  span_daily_counters = 0
  project             = "examples"
  environment         = "complete"
}

output "instance_id" { value = module.apm.instance_id }
''',
    )


def main() -> None:
    postgresql()
    elasticsearch()
    ckafka()
    apm()


if __name__ == "__main__":
    main()
