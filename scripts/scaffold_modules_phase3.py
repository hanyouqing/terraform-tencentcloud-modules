#!/usr/bin/env python3
"""Generate platform Tencent Cloud Terraform modules."""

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


def tke_module() -> None:
    m = ROOT / "tke"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "cluster_name" {
  type        = string
  description = "TKE cluster name"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_ids" {
  type        = list(string)
  description = "Worker subnet IDs"
}

variable "cluster_version" {
  type        = string
  description = "Kubernetes version"
  default     = "1.28.3"
}

variable "cluster_cidr" {
  type        = string
  description = "Pod CIDR (must not overlap VPC)"
  default     = "172.16.0.0/16"
}

variable "service_cidr" {
  type        = string
  description = "Service CIDR"
  default     = "192.168.128.0/17"
}

variable "cluster_max_pod_num" {
  type        = number
  description = "Max pods per node"
  default     = 64
}

variable "cluster_max_service_num" {
  type        = number
  description = "Max services in cluster"
  default     = 1024
}

variable "cluster_os" {
  type        = string
  description = "Node OS"
  default     = "tlinux2.2(tkernel3)x86_64"
}

variable "cluster_deploy_type" {
  type        = string
  description = "MANAGED_CLUSTER or INDEPENDENT_CLUSTER"
  default     = "MANAGED_CLUSTER"
}

variable "network_type" {
  type        = string
  description = "GR or VPC-CNI"
  default     = "GR"
}

variable "deletion_protection" {
  type        = bool
  description = "Enable deletion protection"
  default     = true
}

variable "worker_instances" {
  type = list(object({
    instance_type      = string
    availability_zone  = string
    subnet_id          = string
    instance_charge_type = optional(string, "POSTPAID_BY_HOUR")
    system_disk_type   = optional(string, "CLOUD_PREMIUM")
    system_disk_size   = optional(number, 50)
    data_disk_type     = optional(string, "CLOUD_PREMIUM")
    data_disk_size     = optional(number, 100)
    desired_count      = optional(number, 1)
  }))
  description = "Managed node pool worker configuration"
  default     = []
}

variable "node_pool_name" {
  type        = string
  description = "Node pool name"
  default     = "default-pool"
}

variable "create_node_pool" {
  type        = bool
  description = "Create a managed node pool"
  default     = true
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("tke") + '''
resource "tencentcloud_kubernetes_cluster" "this" {
  cluster_name                    = var.cluster_name
  vpc_id                          = var.vpc_id
  cluster_cidr                    = var.cluster_cidr
  cluster_version                 = var.cluster_version
  cluster_os                      = var.cluster_os
  cluster_deploy_type             = var.cluster_deploy_type
  network_type                    = var.network_type
  cluster_max_pod_num             = var.cluster_max_pod_num
  cluster_max_service_num         = var.cluster_max_service_num
  service_cidr                    = var.service_cidr
  deletion_protection             = var.deletion_protection
  cluster_internet                = false
  cluster_intranet                = true
  ignore_cluster_cidr_conflict    = false
  tags                            = local.default_tags

  dynamic "worker_config" {
    for_each = length(var.worker_instances) > 0 && !var.create_node_pool ? var.worker_instances : []
    content {
      instance_type      = worker_config.value.instance_type
      availability_zone  = worker_config.value.availability_zone
      subnet_id          = worker_config.value.subnet_id
      instance_charge_type = worker_config.value.instance_charge_type
      system_disk_type   = worker_config.value.system_disk_type
      system_disk_size   = worker_config.value.system_disk_size
      data_disk {
        disk_type = worker_config.value.data_disk_size > 0 ? worker_config.value.data_disk_type : null
        disk_size = worker_config.value.data_disk_size
      }
      count = worker_config.value.desired_count
    }
  }
}

resource "tencentcloud_kubernetes_node_pool" "this" {
  count = var.create_node_pool && length(var.worker_instances) > 0 ? 1 : 0

  name                = var.node_pool_name
  cluster_id          = tencentcloud_kubernetes_cluster.this.id
  max_size            = max([for w in var.worker_instances : w.desired_count]...)
  min_size            = 1
  desired_capacity    = sum([for w in var.worker_instances : w.desired_count])
  vpc_id              = var.vpc_id
  subnet_ids          = var.subnet_ids
  retry_policy        = "INCREMENTAL_INTERVALS"
  enable_autoscaling  = true
  multi_zone_subnet_policy = "EQUALITY"

  auto_scaling_config {
    instance_type      = var.worker_instances[0].instance_type
    system_disk_type   = var.worker_instances[0].system_disk_type
    system_disk_size   = var.worker_instances[0].system_disk_size
    security_group_ids = []

    data_disk {
      disk_type = var.worker_instances[0].data_disk_type
      disk_size = var.worker_instances[0].data_disk_size
    }
  }

  labels = {
    ManagedBy = "terraform"
  }
}
''')

    write(m / "outputs.tf", '''
output "cluster_id" {
  description = "TKE cluster ID"
  value       = tencentcloud_kubernetes_cluster.this.id
}

output "cluster_name" {
  description = "TKE cluster name"
  value       = tencentcloud_kubernetes_cluster.this.cluster_name
}

output "kube_config" {
  description = "Kubeconfig (sensitive)"
  value       = tencentcloud_kubernetes_cluster.this.kube_config
  sensitive   = true
}

output "node_pool_id" {
  description = "Managed node pool ID"
  value       = try(tencentcloud_kubernetes_node_pool.this[0].id, null)
}
''')
    write(m / "README.md", "# TKE Module\n\nManaged Tencent Kubernetes Engine cluster with optional autoscaling node pool.\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var() + '''
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "availability_zone" { type = string }
''')
    write(m / "examples/basic/main.tf", '''
module "tke" {
  source = "../.."

  cluster_name        = "basic-tke"
  vpc_id              = var.vpc_id
  subnet_ids          = var.subnet_ids
  deletion_protection = false
  create_node_pool    = true
  worker_instances = [
    {
      instance_type     = "S5.MEDIUM4"
      availability_zone = var.availability_zone
      subnet_id         = var.subnet_ids[0]
      desired_count     = 1
    }
  ]
  project     = "examples"
  environment = "basic"
}
''')
    write(m / "examples/basic/outputs.tf", "output \"cluster_id\" { value = module.tke.cluster_id }\n")
    write(m / "examples/basic/README.md", "# TKE Basic Example\n")
    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var() + '''
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "availability_zones" { type = list(string) }
''')
    write(m / "examples/complete/main.tf", '''
module "tke" {
  source = "../.."

  cluster_name        = "complete-tke"
  vpc_id              = var.vpc_id
  subnet_ids          = var.subnet_ids
  cluster_version     = "1.28.3"
  deletion_protection = true
  create_node_pool    = true
  worker_instances = [
    {
      instance_type     = "S5.LARGE8"
      availability_zone = var.availability_zones[0]
      subnet_id         = var.subnet_ids[0]
      desired_count     = 2
      system_disk_type  = "CLOUD_SSD"
      data_disk_size    = 200
    }
  ]
  project     = "examples"
  environment = "complete"
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "cluster_id" { value = module.tke.cluster_id }
output "node_pool_id" { value = module.tke.node_pool_id }
''')
    write(m / "examples/complete/README.md", "# TKE Complete Example\n")


def cfs_module() -> None:
    m = ROOT / "cfs"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "name" {
  type        = string
  description = "CFS file system name"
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

variable "protocol" {
  type        = string
  description = "NFS or CIFS"
  default     = "NFS"
}

variable "storage_type" {
  type        = string
  description = "SD or HP or TB"
  default     = "SD"
}

variable "access_group_name" {
  type        = string
  description = "Permission group name"
  default     = "default-cfs-pgroup"
}

variable "access_rules" {
  type = list(object({
    auth_client_ip = string
    priority       = optional(number, 1)
    rw_permission  = optional(string, "rw")
    user_permission = optional(string, "no_root_squash")
  }))
  description = "CFS permission group rules (prefer private CIDRs)"
  default     = []
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("cfs") + '''
resource "tencentcloud_cfs_access_group" "this" {
  name        = var.access_group_name
  description = "Managed by Terraform"
}

resource "tencentcloud_cfs_access_rule" "this" {
  count = length(var.access_rules)

  access_group_id  = tencentcloud_cfs_access_group.this.id
  auth_client_ip   = var.access_rules[count.index].auth_client_ip
  priority         = var.access_rules[count.index].priority
  rw_permission    = var.access_rules[count.index].rw_permission
  user_permission  = var.access_rules[count.index].user_permission
}

resource "tencentcloud_cfs_file_system" "this" {
  name              = var.name
  availability_zone = var.availability_zone
  access_group_id   = tencentcloud_cfs_access_group.this.id
  protocol          = var.protocol
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  storage_type      = var.storage_type
  tags              = local.default_tags
}
''')

    write(m / "outputs.tf", '''
output "file_system_id" {
  description = "CFS file system ID"
  value       = tencentcloud_cfs_file_system.this.id
}

output "access_group_id" {
  description = "CFS access group ID"
  value       = tencentcloud_cfs_access_group.this.id
}

output "mount_ip" {
  description = "CFS mount IP"
  value       = tencentcloud_cfs_file_system.this.mount_ip
}
''')
    write(m / "README.md", "# CFS Module\n\nCloud File Storage with permission group and VPC mount.\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var() + '''
variable "availability_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "client_cidr" {
  type    = string
  default = "10.0.0.0/16"
}
''')
    write(m / "examples/basic/main.tf", '''
module "cfs" {
  source = "../.."

  name              = "basic-cfs"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  access_rules = [
    {
      auth_client_ip = var.client_cidr
      rw_permission  = "rw"
    }
  ]
  project     = "examples"
  environment = "basic"
}
''')
    write(m / "examples/basic/outputs.tf", "output \"file_system_id\" { value = module.cfs.file_system_id }\n")
    write(m / "examples/basic/README.md", "# CFS Basic Example\n")
    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var() + '''
variable "availability_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
''')
    write(m / "examples/complete/main.tf", '''
module "cfs" {
  source = "../.."

  name              = "complete-cfs"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  storage_type      = "HP"
  access_rules = [
    {
      auth_client_ip    = "10.0.0.0/8"
      priority          = 1
      rw_permission     = "rw"
      user_permission   = "no_root_squash"
    }
  ]
  project     = "examples"
  environment = "complete"
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "file_system_id" { value = module.cfs.file_system_id }
output "mount_ip" { value = module.cfs.mount_ip }
''')
    write(m / "examples/complete/README.md", "# CFS Complete Example\n")


def cam_module() -> None:
    m = ROOT / "cam"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "roles" {
  type = map(object({
    description          = optional(string, "Managed by Terraform")
    console_login        = optional(bool, false)
    session_duration     = optional(number, 7200)
    document             = string
    policy_document      = optional(string, null)
    policy_names         = optional(list(string), [])
  }))
  description = "Map of CAM roles. document is the trust policy JSON."
  default     = {}
}

variable "users" {
  type = map(object({
    remark            = optional(string, "")
    console_login     = optional(bool, false)
    use_api           = optional(bool, true)
    need_reset_password = optional(bool, true)
    email             = optional(string, null)
    phone_num         = optional(string, null)
    country_code      = optional(string, "86")
    force_delete      = optional(bool, false)
    policy_names      = optional(list(string), [])
  }))
  description = "Map of CAM users (prefer roles over long-lived users)"
  default     = {}
}

variable "custom_policies" {
  type = map(object({
    description = optional(string, "Managed by Terraform")
    document    = string
    type        = optional(string, "1")
  }))
  description = "Map of custom CAM policies"
  default     = {}
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("cam") + '''
resource "tencentcloud_cam_policy" "this" {
  for_each = var.custom_policies

  name        = each.key
  document    = each.value.document
  description = each.value.description
  type        = each.value.type
}

resource "tencentcloud_cam_role" "this" {
  for_each = var.roles

  name             = each.key
  document         = each.value.document
  description      = each.value.description
  console_login    = each.value.console_login
  session_duration = each.value.session_duration
  tags             = local.default_tags
}

resource "tencentcloud_cam_role_policy_attachment" "named" {
  for_each = {
    for item in flatten([
      for role_key, role in var.roles : [
        for policy in role.policy_names : {
          key         = "${role_key}/${policy}"
          role_name   = role_key
          policy_name = policy
        }
      ]
    ]) : item.key => item
  }

  role_name   = tencentcloud_cam_role.this[each.value.role_name].name
  policy_name = each.value.policy_name
}

resource "tencentcloud_cam_role_policy_attachment_by_name" "custom" {
  for_each = {
    for role_key, role in var.roles : role_key => role
    if role.policy_document != null
  }

  role_name   = tencentcloud_cam_role.this[each.key].name
  policy_name = tencentcloud_cam_policy.this[each.key].name

  depends_on = [tencentcloud_cam_policy.this]
}

resource "tencentcloud_cam_user" "this" {
  for_each = var.users

  name                = each.key
  remark              = each.value.remark
  console_login       = each.value.console_login
  use_api             = each.value.use_api
  need_reset_password = each.value.need_reset_password
  email               = each.value.email
  phone_num           = each.value.phone_num
  country_code        = each.value.country_code
  force_delete        = each.value.force_delete
  tags                = local.default_tags
}

resource "tencentcloud_cam_user_policy_attachment" "this" {
  for_each = {
    for item in flatten([
      for user_key, user in var.users : [
        for policy in user.policy_names : {
          key         = "${user_key}/${policy}"
          user_name   = user_key
          policy_name = policy
        }
      ]
    ]) : item.key => item
  }

  user_name   = tencentcloud_cam_user.this[each.value.user_name].name
  policy_name = each.value.policy_name
}
''')

    write(m / "outputs.tf", '''
output "role_ids" {
  description = "Map of CAM role IDs"
  value       = { for k, v in tencentcloud_cam_role.this : k => v.id }
}

output "policy_ids" {
  description = "Map of custom policy IDs"
  value       = { for k, v in tencentcloud_cam_policy.this : k => v.id }
}

output "user_ids" {
  description = "Map of CAM user IDs"
  value       = { for k, v in tencentcloud_cam_user.this : k => v.id }
}
''')
    write(m / "README.md", "# CAM Module\n\nCloud Access Management roles, custom policies, and optional users.\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var())
    write(m / "examples/basic/main.tf", '''
module "cam" {
  source = "../.."

  roles = {
    cvm-cos-readonly = {
      description = "CVM assume role with COS read-only"
      document = jsonencode({
        version = "2.0"
        statement = [{
          effect = "allow"
          principal = { service = ["cvm.qcloud.com"] }
          action = ["name/sts:AssumeRole"]
        }]
      })
      policy_names = ["QcloudCOSReadonlyAccess"]
    }
  }

  project     = "examples"
  environment = "basic"
}
''')
    write(m / "examples/basic/outputs.tf", "output \"role_ids\" { value = module.cam.role_ids }\n")
    write(m / "examples/basic/README.md", "# CAM Basic Example\n")
    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var())
    write(m / "examples/complete/main.tf", '''
module "cam" {
  source = "../.."

  custom_policies = {
    app-cos-limited = {
      description = "Limited COS access for app"
      document = jsonencode({
        version = "2.0"
        statement = [{
          effect   = "allow"
          action   = ["cos:GetObject", "cos:PutObject"]
          resource = ["qcs::cos:*:*:tf-example-*"]
        }]
      })
    }
  }

  roles = {
    app-runtime = {
      description = "Application runtime role"
      document = jsonencode({
        version = "2.0"
        statement = [{
          effect = "allow"
          principal = { service = ["cvm.qcloud.com"] }
          action = ["name/sts:AssumeRole"]
        }]
      })
      policy_document = "inline"
      policy_names    = []
    }
  }

  project     = "examples"
  environment = "complete"
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "role_ids" { value = module.cam.role_ids }
output "policy_ids" { value = module.cam.policy_ids }
''')
    write(m / "examples/complete/README.md", "# CAM Complete Example\n")


def cls_module() -> None:
    m = ROOT / "cls"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "logsets" {
  type = map(object({
    logset_name = string
    period      = optional(number, 30)
    tags        = optional(map(string), {})
  }))
  description = "Map of CLS logsets"
  default     = {}
}

variable "topics" {
  type = map(object({
    logset_key           = string
    topic_name           = string
    auto_split           = optional(bool, true)
    max_split_partitions = optional(number, 50)
    partition_count      = optional(number, 1)
    period               = optional(number, 30)
    storage_type         = optional(string, "hot")
    describes            = optional(string, "")
    hot_period           = optional(number, null)
  }))
  description = "Map of CLS topics"
  default     = {}
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("cls") + '''
resource "tencentcloud_cls_logset" "this" {
  for_each = var.logsets

  logset_name = each.value.logset_name
  period      = each.value.period
  tags        = merge(local.default_tags, each.value.tags)
}

resource "tencentcloud_cls_topic" "this" {
  for_each = var.topics

  logset_id            = tencentcloud_cls_logset.this[each.value.logset_key].id
  topic_name           = each.value.topic_name
  auto_split           = each.value.auto_split
  max_split_partitions = each.value.max_split_partitions
  partition_count      = each.value.partition_count
  period               = each.value.period
  storage_type         = each.value.storage_type
  describes            = each.value.describes
  hot_period           = each.value.hot_period
  tags                 = local.default_tags
}
''')

    write(m / "outputs.tf", '''
output "logset_ids" {
  description = "Map of CLS logset IDs"
  value       = { for k, v in tencentcloud_cls_logset.this : k => v.id }
}

output "topic_ids" {
  description = "Map of CLS topic IDs"
  value       = { for k, v in tencentcloud_cls_topic.this : k => v.id }
}
''')
    write(m / "README.md", "# CLS Module\n\nCloud Log Service logsets and topics.\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var())
    write(m / "examples/basic/main.tf", '''
module "cls" {
  source = "../.."

  logsets = {
    app = {
      logset_name = "basic-app"
      period      = 7
    }
  }

  topics = {
    access = {
      logset_key = "app"
      topic_name = "access"
      period     = 7
    }
  }

  project     = "examples"
  environment = "basic"
}
''')
    write(m / "examples/basic/outputs.tf", "output \"topic_ids\" { value = module.cls.topic_ids }\n")
    write(m / "examples/basic/README.md", "# CLS Basic Example\n")
    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var())
    write(m / "examples/complete/main.tf", '''
module "cls" {
  source = "../.."

  logsets = {
    prod = {
      logset_name = "complete-prod"
      period      = 30
    }
  }

  topics = {
    app = {
      logset_key           = "prod"
      topic_name           = "app"
      auto_split           = true
      max_split_partitions = 50
      period               = 30
      storage_type         = "hot"
    }
    audit = {
      logset_key   = "prod"
      topic_name   = "audit"
      period       = 90
      storage_type = "cold"
    }
  }

  project     = "examples"
  environment = "complete"
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "logset_ids" { value = module.cls.logset_ids }
output "topic_ids" { value = module.cls.topic_ids }
''')
    write(m / "examples/complete/README.md", "# CLS Complete Example\n")


def kms_module() -> None:
    m = ROOT / "kms"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "keys" {
  type = map(object({
    alias                = string
    description          = optional(string, "Managed by Terraform")
    key_usage            = optional(string, "ENCRYPT_DECRYPT")
    is_enabled           = optional(bool, true)
    pending_delete_window_in_days = optional(number, 7)
    rotation_enabled     = optional(bool, true)
    tags                 = optional(map(string), {})
  }))
  description = "Map of CMK keys"
  default     = {}
}

variable "secrets" {
  type = map(object({
    secret_name   = string
    description   = optional(string, "Managed by Terraform")
    secret_type   = optional(number, 0)
    kms_key_id    = optional(string, null)
    recovery_window_in_days = optional(number, 7)
    is_enabled    = optional(bool, true)
    secret_string = optional(string, null)
  }))
  description = "Map of SSM secrets (secret_string is sensitive)"
  default     = {}
  sensitive   = true
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("kms") + '''
resource "tencentcloud_kms_key" "this" {
  for_each = var.keys

  alias                       = each.value.alias
  description                 = each.value.description
  key_usage                   = each.value.key_usage
  is_enabled                  = each.value.is_enabled
  pending_delete_window_in_days = each.value.pending_delete_window_in_days
  rotation_enabled            = each.value.rotation_enabled
  tags                        = merge(local.default_tags, each.value.tags)
}

resource "tencentcloud_ssm_secret" "this" {
  for_each = var.secrets

  secret_name             = each.value.secret_name
  description             = each.value.description
  secret_type             = each.value.secret_type
  kms_key_id              = each.value.kms_key_id != null ? each.value.kms_key_id : try(tencentcloud_kms_key.this[each.key].id, null)
  recovery_window_in_days = each.value.recovery_window_in_days
  is_enabled              = each.value.is_enabled
  tags                    = local.default_tags
}

resource "tencentcloud_ssm_secret_version" "this" {
  for_each = {
    for k, v in var.secrets : k => v
    if v.secret_string != null
  }

  secret_name   = tencentcloud_ssm_secret.this[each.key].secret_name
  secret_binary = null
  version_id    = "v1"
  secret_string = each.value.secret_string
}
''')

    write(m / "outputs.tf", '''
output "key_ids" {
  description = "Map of KMS key IDs"
  value       = { for k, v in tencentcloud_kms_key.this : k => v.id }
}

output "secret_names" {
  description = "Map of SSM secret names"
  value       = { for k, v in tencentcloud_ssm_secret.this : k => v.secret_name }
}
''')
    write(m / "README.md", "# KMS / SSM Module\n\nCustomer master keys and Secrets Manager secrets.\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var())
    write(m / "examples/basic/main.tf", '''
module "kms" {
  source = "../.."

  keys = {
    app = {
      alias            = "basic-app-cmk"
      rotation_enabled = true
    }
  }

  project     = "examples"
  environment = "basic"
}
''')
    write(m / "examples/basic/outputs.tf", "output \"key_ids\" { value = module.kms.key_ids }\n")
    write(m / "examples/basic/README.md", "# KMS Basic Example\n")
    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var() + '''
variable "db_password" {
  type      = string
  sensitive = true
}
''')
    write(m / "examples/complete/main.tf", '''
module "kms" {
  source = "../.."

  keys = {
    app = {
      alias            = "complete-app-cmk"
      rotation_enabled = true
      description      = "App encryption key"
    }
  }

  secrets = {
    app = {
      secret_name   = "complete-db-password"
      secret_string = var.db_password
    }
  }

  project     = "examples"
  environment = "complete"
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "key_ids" { value = module.kms.key_ids }
output "secret_names" { value = module.kms.secret_names }
''')
    write(m / "examples/complete/README.md", "# KMS Complete Example\n")


def vpn_module() -> None:
    m = ROOT / "vpn"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "vpn_gateway_name" {
  type        = string
  description = "VPN gateway name"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "bandwidth" {
  type        = number
  description = "VPN gateway bandwidth Mbps"
  default     = 10
}

variable "charge_type" {
  type        = string
  description = "POSTPAID_BY_HOUR or PREPAID_BY_MONTH"
  default     = "POSTPAID_BY_HOUR"
}

variable "zone" {
  type        = string
  description = "Availability zone for VPN gateway"
  default     = null
}

variable "customer_gateways" {
  type = map(object({
    name              = string
    public_ip_address = string
  }))
  description = "Customer (on-prem) gateways"
  default     = {}
}

variable "vpn_connections" {
  type = map(object({
    name                = string
    customer_gateway_key = string
    pre_share_key       = string
    ike_proto_encry_algorithm = optional(string, "3DES-CBC")
    ike_proto_authen_algorithm = optional(string, "MD5")
    ike_local_identity  = optional(string, "ADDRESS")
    ike_remote_identity = optional(string, "ADDRESS")
    ike_local_address   = optional(string, null)
    ike_remote_address  = optional(string, null)
    ike_dh_group_name   = optional(string, "GROUP1")
    ike_sa_lifetime_seconds = optional(number, 86400)
    ipsec_encrypt_algorithm = optional(string, "3DES-CBC")
    ipsec_integrity_algorithm = optional(string, "MD5")
    ipsec_sa_lifetime_seconds = optional(number, 3600)
    ipsec_pfs_dh_group  = optional(string, "DH-GROUP1")
    security_group_policy = list(object({
      local_cidr_block  = string
      remote_cidr_block = list(string)
    }))
  }))
  description = "Site-to-site VPN connections"
  default     = {}
  sensitive   = true
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("vpn") + '''
resource "tencentcloud_vpn_gateway" "this" {
  name        = var.vpn_gateway_name
  vpc_id      = var.vpc_id
  bandwidth   = var.bandwidth
  charge_type = var.charge_type
  zone        = var.zone
  tags        = local.default_tags
}

resource "tencentcloud_vpn_customer_gateway" "this" {
  for_each = var.customer_gateways

  name              = each.value.name
  public_ip_address = each.value.public_ip_address
  tags              = local.default_tags
}

resource "tencentcloud_vpn_connection" "this" {
  for_each = var.vpn_connections

  name                       = each.value.name
  vpc_id                     = var.vpc_id
  vpn_gateway_id             = tencentcloud_vpn_gateway.this.id
  customer_gateway_id        = tencentcloud_vpn_customer_gateway.this[each.value.customer_gateway_key].id
  pre_share_key              = each.value.pre_share_key
  ike_proto_encry_algorithm  = each.value.ike_proto_encry_algorithm
  ike_proto_authen_algorithm = each.value.ike_proto_authen_algorithm
  ike_local_identity         = each.value.ike_local_identity
  ike_remote_identity        = each.value.ike_remote_identity
  ike_local_address          = each.value.ike_local_address
  ike_remote_address         = each.value.ike_remote_address
  ike_dh_group_name          = each.value.ike_dh_group_name
  ike_sa_lifetime_seconds    = each.value.ike_sa_lifetime_seconds
  ipsec_encrypt_algorithm    = each.value.ipsec_encrypt_algorithm
  ipsec_integrity_algorithm  = each.value.ipsec_integrity_algorithm
  ipsec_sa_lifetime_seconds  = each.value.ipsec_sa_lifetime_seconds
  ipsec_pfs_dh_group         = each.value.ipsec_pfs_dh_group
  tags                       = local.default_tags

  dynamic "security_group_policy" {
    for_each = each.value.security_group_policy
    content {
      local_cidr_block  = security_group_policy.value.local_cidr_block
      remote_cidr_block = security_group_policy.value.remote_cidr_block
    }
  }
}
''')

    write(m / "outputs.tf", '''
output "vpn_gateway_id" {
  description = "VPN gateway ID"
  value       = tencentcloud_vpn_gateway.this.id
}

output "vpn_gateway_public_ip" {
  description = "VPN gateway public IP"
  value       = tencentcloud_vpn_gateway.this.public_ip_address
}

output "customer_gateway_ids" {
  description = "Map of customer gateway IDs"
  value       = { for k, v in tencentcloud_vpn_customer_gateway.this : k => v.id }
}

output "vpn_connection_ids" {
  description = "Map of VPN connection IDs"
  value       = { for k, v in tencentcloud_vpn_connection.this : k => v.id }
}
''')
    write(m / "README.md", "# VPN Module\n\nSite-to-site VPN gateway, customer gateways, and IPsec connections.\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var() + '''
variable "vpc_id" { type = string }
''')
    write(m / "examples/basic/main.tf", '''
module "vpn" {
  source = "../.."

  vpn_gateway_name = "basic-vpngw"
  vpc_id           = var.vpc_id
  bandwidth        = 5
  project          = "examples"
  environment      = "basic"
}
''')
    write(m / "examples/basic/outputs.tf", "output \"vpn_gateway_id\" { value = module.vpn.vpn_gateway_id }\n")
    write(m / "examples/basic/README.md", "# VPN Basic Example\n")
    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var() + '''
variable "vpc_id" { type = string }
variable "customer_public_ip" { type = string }
variable "pre_share_key" {
  type      = string
  sensitive = true
}
variable "local_cidr" {
  type    = string
  default = "10.0.0.0/16"
}
variable "remote_cidrs" {
  type    = list(string)
  default = ["192.168.0.0/16"]
}
''')
    write(m / "examples/complete/main.tf", '''
module "vpn" {
  source = "../.."

  vpn_gateway_name = "complete-vpngw"
  vpc_id           = var.vpc_id
  bandwidth        = 20

  customer_gateways = {
    hq = {
      name              = "hq-cgw"
      public_ip_address = var.customer_public_ip
    }
  }

  vpn_connections = {
    hq = {
      name                 = "hq-connection"
      customer_gateway_key = "hq"
      pre_share_key        = var.pre_share_key
      security_group_policy = [
        {
          local_cidr_block  = var.local_cidr
          remote_cidr_block = var.remote_cidrs
        }
      ]
    }
  }

  project     = "examples"
  environment = "complete"
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "vpn_gateway_id" { value = module.vpn.vpn_gateway_id }
output "vpn_connection_ids" { value = module.vpn.vpn_connection_ids }
''')
    write(m / "examples/complete/README.md", "# VPN Complete Example\n")


def monitor_module() -> None:
    m = ROOT / "monitor"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "alarm_policies" {
  type = map(object({
    policy_name  = string
    monitor_type = optional(string, "MT_QCE")
    enable       = optional(bool, true)
    namespace     = optional(number, 0)
    notice_ids   = optional(list(string), [])
    conditions = list(object({
      metric_name      = string
      calc_type        = string
      calc_value       = string
      calc_period      = optional(string, "60")
      continue_period  = optional(string, "5")
      alarm_notify_type = optional(number, 0)
      alarm_notify_period = optional(number, 0)
    }))
  }))
  description = "Map of Cloud Monitor alarm policies"
  default     = {}
}

variable "notice_name" {
  type        = string
  description = "Optional notice template name"
  default     = null
}

variable "notice_user_ids" {
  type        = list(string)
  description = "User IDs for notice template"
  default     = []
}

variable "notice_channels" {
  type        = list(string)
  description = "Channels: EMAIL, SMS, SITE, CALL, WECHAT, etc."
  default     = ["EMAIL", "SMS"]
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("monitor") + '''
resource "tencentcloud_monitor_alarm_notice" "this" {
  count = var.notice_name != null ? 1 : 0

  notice_name = var.notice_name
  notice_type = "ALL"
  notice_language = "zh-CN"

  user_notices {
    receiver_type = "USER"
    user_ids      = [for id in var.notice_user_ids : tonumber(id)]
    channel       = var.notice_channels
    start_time    = 0
    end_time      = 86399
  }
}

resource "tencentcloud_monitor_alarm_policy" "this" {
  for_each = var.alarm_policies

  policy_name  = each.value.policy_name
  monitor_type = each.value.monitor_type
  enable       = each.value.enable
  namespace     = each.value.namespace
  notice_ids   = length(each.value.notice_ids) > 0 ? each.value.notice_ids : (
    var.notice_name != null ? [tencentcloud_monitor_alarm_notice.this[0].id] : null
  )

  conditions {
    dynamic "rules" {
      for_each = each.value.conditions
      content {
        metric_name         = rules.value.metric_name
        calc_type           = rules.value.calc_type
        calc_value          = rules.value.calc_value
        calc_period         = rules.value.calc_period
        continue_period     = rules.value.continue_period
        alarm_notify_type   = rules.value.alarm_notify_type
        alarm_notify_period = rules.value.alarm_notify_period
      }
    }
  }
}
''')

    write(m / "outputs.tf", '''
output "alarm_policy_ids" {
  description = "Map of alarm policy IDs"
  value       = { for k, v in tencentcloud_monitor_alarm_policy.this : k => v.id }
}

output "notice_id" {
  description = "Alarm notice ID"
  value       = try(tencentcloud_monitor_alarm_notice.this[0].id, null)
}
''')
    write(m / "README.md", "# Monitor Module\n\nCloud Monitor alarm notices and policies.\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var())
    write(m / "examples/basic/main.tf", '''
module "monitor" {
  source = "../.."

  alarm_policies = {
    cvm_cpu = {
      policy_name = "basic-cvm-cpu"
      namespace    = "cvm_device"
      conditions = [
        {
          metric_name = "CpuUsage"
          calc_type   = ">"
          calc_value  = "80"
        }
      ]
    }
  }

  project     = "examples"
  environment = "basic"
}
''')
    write(m / "examples/basic/outputs.tf", "output \"alarm_policy_ids\" { value = module.monitor.alarm_policy_ids }\n")
    write(m / "examples/basic/README.md", "# Monitor Basic Example\n")
    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var() + '''
variable "notice_user_ids" {
  type = list(string)
}
''')
    write(m / "examples/complete/main.tf", '''
module "monitor" {
  source = "../.."

  notice_name     = "complete-ops-notice"
  notice_user_ids = var.notice_user_ids
  notice_channels = ["EMAIL", "SMS"]

  alarm_policies = {
    cvm_cpu = {
      policy_name = "complete-cvm-cpu"
      namespace    = "cvm_device"
      conditions = [
        {
          metric_name     = "CpuUsage"
          calc_type       = ">"
          calc_value      = "85"
          continue_period = "3"
        }
      ]
    }
  }

  project     = "examples"
  environment = "complete"
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "alarm_policy_ids" { value = module.monitor.alarm_policy_ids }
output "notice_id" { value = module.monitor.notice_id }
''')
    write(m / "examples/complete/README.md", "# Monitor Complete Example\n")


if __name__ == "__main__":
    tke_module()
    cfs_module()
    cam_module()
    cls_module()
    kms_module()
    vpn_module()
    monitor_module()
    print("phase3 done")
