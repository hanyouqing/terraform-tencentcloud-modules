#!/usr/bin/env python3
"""Generate remaining Tencent Cloud Terraform modules."""

from pathlib import Path
import importlib.util

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("scaffold", ROOT / "scripts" / "scaffold_modules.py")
sc = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sc)

PROVIDER = sc.PROVIDER
COMMON_TAGS_VARS = sc.COMMON_TAGS_VARS
write = sc.write
default_tags = sc.default_tags
example_versions = sc.example_versions
example_region_var = sc.example_region_var


def cbs_module() -> None:
    m = ROOT / "cbs"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "disks" {
  type = map(object({
    availability_zone = string
    storage_size      = number
    storage_type      = optional(string, "CLOUD_PREMIUM")
    encrypt           = optional(bool, true)
    disk_name         = optional(string, null)
    charge_type       = optional(string, "POSTPAID_BY_HOUR")
    snapshot_id       = optional(string, null)
    throughput_performance = optional(number, null)
    attach_instance_id = optional(string, null)
  }))
  description = "Map of CBS disks to create"
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("cbs") + '''
resource "tencentcloud_cbs_storage" "this" {
  for_each = var.disks

  storage_name           = coalesce(each.value.disk_name, each.key)
  storage_type           = each.value.storage_type
  storage_size           = each.value.storage_size
  availability_zone      = each.value.availability_zone
  encrypt                = each.value.encrypt
  charge_type            = each.value.charge_type
  snapshot_id            = each.value.snapshot_id
  throughput_performance = each.value.throughput_performance
  tags                   = local.default_tags
}

resource "tencentcloud_cbs_storage_attachment" "this" {
  for_each = {
    for k, v in var.disks : k => v
    if v.attach_instance_id != null
  }

  storage_id  = tencentcloud_cbs_storage.this[each.key].id
  instance_id = each.value.attach_instance_id
}
''')

    write(m / "outputs.tf", '''
output "disk_ids" {
  description = "Map of CBS disk IDs"
  value       = { for k, v in tencentcloud_cbs_storage.this : k => v.id }
}
''')
    write(m / "README.md", "# CBS Module\n\nEncrypted Cloud Block Storage disks with optional instance attachment.\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var() + '''
variable "availability_zone" {
  type    = string
  default = "ap-guangzhou-3"
}
''')
    write(m / "examples/basic/main.tf", '''
module "cbs" {
  source = "../.."

  disks = {
    data = {
      availability_zone = var.availability_zone
      storage_size      = 100
      storage_type      = "CLOUD_PREMIUM"
      encrypt           = true
    }
  }

  project     = "examples"
  environment = "basic"
}
''')
    write(m / "examples/basic/outputs.tf", "output \"disk_ids\" { value = module.cbs.disk_ids }\n")
    write(m / "examples/basic/README.md", "# CBS Basic Example\n")
    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var() + '''
variable "availability_zone" {
  type    = string
  default = "ap-guangzhou-3"
}
variable "instance_id" {
  type        = string
  description = "CVM instance to attach the disk to"
  default     = null
}
''')
    write(m / "examples/complete/main.tf", '''
module "cbs" {
  source = "../.."

  disks = {
    data = {
      availability_zone  = var.availability_zone
      storage_size       = 500
      storage_type       = "CLOUD_SSD"
      encrypt            = true
      attach_instance_id = var.instance_id
    }
  }

  project     = "examples"
  environment = "complete"
}
''')
    write(m / "examples/complete/outputs.tf", "output \"disk_ids\" { value = module.cbs.disk_ids }\n")
    write(m / "examples/complete/README.md", "# CBS Complete Example\n")


def clb_module() -> None:
    m = ROOT / "clb"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "clb_name" {
  type        = string
  description = "CLB instance name"
}

variable "network_type" {
  type        = string
  description = "OPEN or INTERNAL"
  default     = "INTERNAL"

  validation {
    condition     = contains(["OPEN", "INTERNAL"], var.network_type)
    error_message = "network_type must be OPEN or INTERNAL."
  }
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID (required for INTERNAL)"
  default     = null
}

variable "project_id" {
  type        = number
  description = "Project ID"
  default     = 0
}

variable "security_groups" {
  type        = list(string)
  description = "Security group IDs"
  default     = []
}

variable "internet_bandwidth_max_out" {
  type        = number
  description = "Max outbound bandwidth for OPEN CLB"
  default     = 10
}

variable "internet_charge_type" {
  type        = string
  description = "TRAFFIC_POSTPAID_BY_HOUR or BANDWIDTH_POSTPAID_BY_HOUR"
  default     = "TRAFFIC_POSTPAID_BY_HOUR"
}

variable "sla_type" {
  type        = string
  description = "Performance specification (e.g. clb.c2.medium). Empty uses shared."
  default     = null
}

variable "listeners" {
  type = map(object({
    protocol                = string
    port                    = number
    listener_name           = optional(string, null)
    scheduler               = optional(string, "WRR")
    session_expire_time     = optional(number, 0)
    health_check            = optional(bool, true)
    health_check_type       = optional(string, null)
    health_check_port       = optional(number, null)
    health_check_interval   = optional(number, 5)
    health_check_health_num = optional(number, 3)
    health_check_unhealth_num = optional(number, 3)
    certificate_id          = optional(string, null)
    sni_switch              = optional(bool, false)
  }))
  description = "Map of CLB listeners"
  default     = {}
}

variable "targets" {
  type = map(object({
    listener_key = string
    instance_id  = optional(string, null)
    eni_ip       = optional(string, null)
    port         = number
    weight       = optional(number, 10)
  }))
  description = "Backend targets attached to listeners"
  default     = {}
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("clb") + '''
resource "tencentcloud_clb_instance" "this" {
  network_type               = var.network_type
  clb_name                   = var.clb_name
  project_id                 = var.project_id
  vpc_id                     = var.vpc_id
  subnet_id                  = var.network_type == "INTERNAL" ? var.subnet_id : null
  security_groups            = length(var.security_groups) > 0 ? var.security_groups : null
  internet_bandwidth_max_out = var.network_type == "OPEN" ? var.internet_bandwidth_max_out : null
  internet_charge_type       = var.network_type == "OPEN" ? var.internet_charge_type : null
  sla_type                   = var.sla_type
  tags                       = local.default_tags

  lifecycle {
    precondition {
      condition     = var.network_type != "INTERNAL" || var.subnet_id != null
      error_message = "subnet_id is required when network_type is INTERNAL."
    }
  }
}

resource "tencentcloud_clb_listener" "this" {
  for_each = var.listeners

  clb_id                  = tencentcloud_clb_instance.this.id
  listener_name           = coalesce(each.value.listener_name, each.key)
  protocol                = each.value.protocol
  port                    = each.value.port
  scheduler               = each.value.scheduler
  session_expire_time     = each.value.session_expire_time
  health_check_switch     = each.value.health_check
  health_check_type       = each.value.health_check_type
  health_check_port       = each.value.health_check_port
  health_check_interval_time = each.value.health_check_interval
  health_check_health_num = each.value.health_check_health_num
  health_check_unhealth_num = each.value.health_check_unhealth_num
  certificate_ssl_mode    = each.value.certificate_id != null ? "UNIDIRECTIONAL" : null
  certificate_id          = each.value.certificate_id
  sni_switch              = each.value.sni_switch
}

resource "tencentcloud_clb_attachment" "this" {
  for_each = var.targets

  clb_id      = tencentcloud_clb_instance.this.id
  listener_id = tencentcloud_clb_listener.this[each.value.listener_key].listener_id

  targets {
    instance_id = each.value.instance_id
    eni_ip      = each.value.eni_ip
    port        = each.value.port
    weight      = each.value.weight
  }
}
''')

    write(m / "outputs.tf", '''
output "clb_id" {
  description = "CLB instance ID"
  value       = tencentcloud_clb_instance.this.id
}

output "clb_vip" {
  description = "CLB VIP addresses"
  value       = tencentcloud_clb_instance.this.clb_vips
}

output "listener_ids" {
  description = "Map of listener IDs"
  value       = { for k, v in tencentcloud_clb_listener.this : k => v.listener_id }
}
''')
    write(m / "README.md", "# CLB Module\n\nCloud Load Balancer with listeners and backend attachments.\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var() + '''
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
''')
    write(m / "examples/basic/main.tf", '''
module "clb" {
  source = "../.."

  clb_name     = "basic-internal-clb"
  network_type = "INTERNAL"
  vpc_id       = var.vpc_id
  subnet_id    = var.subnet_id
  project      = "examples"
  environment  = "basic"

  listeners = {
    http = {
      protocol = "HTTP"
      port     = 80
    }
  }
}
''')
    write(m / "examples/basic/outputs.tf", "output \"clb_id\" { value = module.clb.clb_id }\n")
    write(m / "examples/basic/README.md", "# CLB Basic Example\n")
    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var() + '''
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "security_groups" {
  type    = list(string)
  default = []
}
variable "backend_instance_id" {
  type    = string
  default = null
}
''')
    write(m / "examples/complete/main.tf", '''
module "clb" {
  source = "../.."

  clb_name        = "complete-internal-clb"
  network_type    = "INTERNAL"
  vpc_id          = var.vpc_id
  subnet_id       = var.subnet_id
  security_groups = var.security_groups
  project         = "examples"
  environment     = "complete"

  listeners = {
    http = {
      protocol            = "HTTP"
      port                = 80
      scheduler           = "WRR"
      session_expire_time = 30
      health_check        = true
    }
  }

  targets = var.backend_instance_id == null ? {} : {
    app = {
      listener_key = "http"
      instance_id  = var.backend_instance_id
      port         = 8080
      weight       = 10
    }
  }
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "clb_id" { value = module.clb.clb_id }
output "listener_ids" { value = module.clb.listener_ids }
''')
    write(m / "examples/complete/README.md", "# CLB Complete Example\n")


def mysql_module() -> None:
    m = ROOT / "mysql"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "instance_name" {
  type        = string
  description = "MySQL instance name"
}

variable "availability_zone" {
  type        = string
  description = "Primary availability zone"
}

variable "first_slave_zone" {
  type        = string
  description = "First slave AZ for multi-AZ (slave_deploy_mode = 1)"
  default     = null
}

variable "engine_version" {
  type        = string
  description = "MySQL engine version"
  default     = "8.0"
}

variable "mem_size" {
  type        = number
  description = "Memory size in MB"
  default     = 4000
}

variable "volume_size" {
  type        = number
  description = "Disk size in GB"
  default     = 200
}

variable "cpu" {
  type        = number
  description = "CPU cores (optional)"
  default     = null
}

variable "charge_type" {
  type        = string
  description = "POSTPAID or PREPAID"
  default     = "POSTPAID"
}

variable "root_password" {
  type        = string
  description = "Root password"
  sensitive   = true
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "security_groups" {
  type        = list(string)
  description = "Security group IDs"
  default     = []
}

variable "intranet_port" {
  type        = number
  description = "Intranet port"
  default     = 3306
}

variable "internet_service" {
  type        = number
  description = "Enable public network: 0 = No, 1 = Yes (prefer 0)"
  default     = 0
}

variable "slave_deploy_mode" {
  type        = number
  description = "0 = single AZ, 1 = multi AZ"
  default     = 1
}

variable "slave_sync_mode" {
  type        = number
  description = "0 = async, 1 = semi-sync, 2 = strong sync"
  default     = 1
}

variable "device_type" {
  type        = string
  description = "UNIVERSAL, EXCLUSIVE, BASIC_V2, CLOUD_NATIVE_CLUSTER, ..."
  default     = "UNIVERSAL"
}

variable "destroy_protect" {
  type        = string
  description = "on or off"
  default     = "on"
}

variable "parameters" {
  type        = map(string)
  description = "MySQL parameters"
  default = {
    character_set_server = "utf8mb4"
    max_connections      = "1000"
  }
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("mysql") + '''
resource "tencentcloud_mysql_instance" "this" {
  instance_name     = var.instance_name
  availability_zone = var.availability_zone
  first_slave_zone  = var.slave_deploy_mode == 1 ? var.first_slave_zone : null
  engine_version    = var.engine_version
  mem_size          = var.mem_size
  volume_size       = var.volume_size
  cpu               = var.cpu
  charge_type       = var.charge_type
  root_password     = var.root_password
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_groups   = length(var.security_groups) > 0 ? var.security_groups : null
  intranet_port     = var.intranet_port
  internet_service  = var.internet_service
  slave_deploy_mode = var.slave_deploy_mode
  slave_sync_mode   = var.slave_sync_mode
  device_type       = var.device_type
  destroy_protect   = var.destroy_protect
  parameters        = var.parameters
  tags              = local.default_tags

  timeouts {
    create = "30m"
    delete = "30m"
  }

  lifecycle {
    precondition {
      condition     = var.slave_deploy_mode != 1 || var.first_slave_zone != null
      error_message = "first_slave_zone is required when slave_deploy_mode is 1."
    }
  }
}
''')

    write(m / "outputs.tf", '''
output "instance_id" {
  description = "MySQL instance ID"
  value       = tencentcloud_mysql_instance.this.id
}

output "intranet_ip" {
  description = "Intranet IP"
  value       = tencentcloud_mysql_instance.this.intranet_ip
}

output "intranet_port" {
  description = "Intranet port"
  value       = tencentcloud_mysql_instance.this.intranet_port
}
''')
    write(m / "README.md", "# MySQL Module\n\nTencentDB for MySQL with multi-AZ defaults, destroy protection, and private-only access.\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var() + '''
variable "availability_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "security_groups" {
  type    = list(string)
  default = []
}
variable "root_password" {
  type      = string
  sensitive = true
}
''')
    write(m / "examples/basic/main.tf", '''
module "mysql" {
  source = "../.."

  instance_name     = "basic-mysql"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_groups   = var.security_groups
  root_password     = var.root_password
  slave_deploy_mode = 0
  destroy_protect   = "off"
  mem_size          = 2000
  volume_size       = 100
  project           = "examples"
  environment       = "basic"
}
''')
    write(m / "examples/basic/outputs.tf", "output \"instance_id\" { value = module.mysql.instance_id }\n")
    write(m / "examples/basic/README.md", "# MySQL Basic Example\n")
    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var() + '''
variable "availability_zone" { type = string }
variable "first_slave_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "security_groups" {
  type    = list(string)
  default = []
}
variable "root_password" {
  type      = string
  sensitive = true
}
''')
    write(m / "examples/complete/main.tf", '''
module "mysql" {
  source = "../.."

  instance_name     = "complete-mysql"
  availability_zone = var.availability_zone
  first_slave_zone  = var.first_slave_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_groups   = var.security_groups
  root_password     = var.root_password
  slave_deploy_mode = 1
  slave_sync_mode   = 1
  destroy_protect   = "on"
  engine_version    = "8.0"
  mem_size          = 8000
  volume_size       = 500
  project           = "examples"
  environment       = "complete"
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "instance_id" { value = module.mysql.instance_id }
output "intranet_ip" { value = module.mysql.intranet_ip }
''')
    write(m / "examples/complete/README.md", "# MySQL Complete Example\n")


def redis_module() -> None:
    m = ROOT / "redis"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "name" {
  type        = string
  description = "Redis instance name"
}

variable "availability_zone" {
  type        = string
  description = "Availability zone"
}

variable "type_id" {
  type        = number
  description = "Redis type ID (e.g. 15 = Redis 6.2 standard, 16 = cluster)"
  default     = 15
}

variable "mem_size" {
  type        = number
  description = "Memory size in MB"
  default     = 1024
}

variable "password" {
  type        = string
  description = "Redis password (8-16 chars)"
  sensitive   = true
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "security_groups" {
  type        = list(string)
  description = "Security group IDs"
  default     = []
}

variable "port" {
  type        = number
  description = "Redis port"
  default     = 6379
}

variable "charge_type" {
  type        = string
  description = "POSTPAID or PREPAID"
  default     = "POSTPAID"
}

variable "redis_shard_num" {
  type        = number
  description = "Shard count (cluster editions)"
  default     = 1
}

variable "redis_replicas_num" {
  type        = number
  description = "Replica count"
  default     = 1
}

variable "replica_zone_ids" {
  type        = list(number)
  description = "Replica zone IDs for multi-AZ"
  default     = []
}

variable "replicas_read_only" {
  type        = bool
  description = "Enable replica read-only"
  default     = false
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("redis") + '''
resource "tencentcloud_redis_instance" "this" {
  name                 = var.name
  availability_zone    = var.availability_zone
  type_id              = var.type_id
  mem_size             = var.mem_size
  password             = var.password
  vpc_id               = var.vpc_id
  subnet_id            = var.subnet_id
  security_groups      = length(var.security_groups) > 0 ? var.security_groups : null
  port                 = var.port
  charge_type          = var.charge_type
  redis_shard_num      = var.redis_shard_num
  redis_replicas_num   = var.redis_replicas_num
  replica_zone_ids     = length(var.replica_zone_ids) > 0 ? var.replica_zone_ids : null
  replicas_read_only   = var.replicas_read_only
  tags                 = local.default_tags
}
''')

    write(m / "outputs.tf", '''
output "instance_id" {
  description = "Redis instance ID"
  value       = tencentcloud_redis_instance.this.id
}

output "ip" {
  description = "Redis private IP"
  value       = tencentcloud_redis_instance.this.ip
}

output "port" {
  description = "Redis port"
  value       = tencentcloud_redis_instance.this.port
}

output "status" {
  description = "Instance status"
  value       = tencentcloud_redis_instance.this.status
}
''')
    write(m / "README.md", "# Redis Module\n\nTencentDB for Redis (memory edition) with VPC-only access.\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var() + '''
variable "availability_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "password" {
  type      = string
  sensitive = true
}
''')
    write(m / "examples/basic/main.tf", '''
module "redis" {
  source = "../.."

  name              = "basic-redis"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  password          = var.password
  mem_size          = 1024
  type_id           = 15
  project           = "examples"
  environment       = "basic"
}
''')
    write(m / "examples/basic/outputs.tf", "output \"instance_id\" { value = module.redis.instance_id }\n")
    write(m / "examples/basic/README.md", "# Redis Basic Example\n")
    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var() + '''
variable "availability_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "security_groups" {
  type    = list(string)
  default = []
}
variable "password" {
  type      = string
  sensitive = true
}
variable "replica_zone_ids" {
  type    = list(number)
  default = []
}
''')
    write(m / "examples/complete/main.tf", '''
module "redis" {
  source = "../.."

  name               = "complete-redis"
  availability_zone  = var.availability_zone
  vpc_id             = var.vpc_id
  subnet_id          = var.subnet_id
  security_groups    = var.security_groups
  password           = var.password
  mem_size           = 4096
  type_id            = 16
  redis_shard_num    = 1
  redis_replicas_num = 2
  replica_zone_ids   = var.replica_zone_ids
  replicas_read_only = true
  project            = "examples"
  environment        = "complete"
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "instance_id" { value = module.redis.instance_id }
output "ip" { value = module.redis.ip }
''')
    write(m / "examples/complete/README.md", "# Redis Complete Example\n")


if __name__ == "__main__":
    cbs_module()
    clb_module()
    mysql_module()
    redis_module()
    print("phase2 done")
