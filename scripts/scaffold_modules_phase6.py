#!/usr/bin/env python3
"""Scaffold emr, clickhouse, oceanus, dlc, scf + AI/LLM docs module."""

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

COMMON = """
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

EX_HDR = """terraform {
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
    path.write_text(content if content.endswith("\n") else content + "\n")
    print(f"wrote {path.relative_to(ROOT)}")


def scaffold(name: str, readme: str, variables: str, main: str, outputs: str, basic: str, complete: str) -> None:
    base = ROOT / name
    write(base / "versions.tf", VERSIONS)
    write(base / "variables.tf", variables + COMMON)
    write(base / "main.tf", default_tags(name) + "\n" + main)
    write(base / "outputs.tf", outputs)
    write(base / "README.md", readme + "\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    write(base / "examples/basic/main.tf", EX_HDR + "\n" + basic)
    write(base / "examples/basic/README.md", f"# Basic {name} example\n")
    write(base / "examples/complete/main.tf", EX_HDR + "\n" + complete)
    write(base / "examples/complete/README.md", f"# Complete {name} example\n")


def emr() -> None:
    scaffold(
        "emr",
        "# EMR Module\n\nTencent Cloud Elastic MapReduce clusters (Hadoop / Spark big-data runtime).",
        '''
variable "instance_name" {
  type        = string
  description = "EMR cluster name"
}

variable "product_id" {
  type        = number
  description = "EMR product ID (see Tencent docs; e.g. 4 = Hadoop)"
  default     = 4
}

variable "availability_zone" {
  type        = string
  description = "Placement zone"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "security_group_id" {
  type        = string
  description = "Security group ID"
}

variable "password" {
  type        = string
  description = "Cluster login password"
  sensitive   = true
}

variable "softwares" {
  type        = list(string)
  description = "Software components"
  default     = ["zookeeper-3.6.1", "hadoop-3.2.2", "spark-3.2.2"]
}

variable "support_ha" {
  type        = number
  description = "0 = no HA, 1 = HA"
  default     = 0
}

variable "pay_mode" {
  type        = number
  description = "0 = postpaid, 1 = prepaid"
  default     = 0
}

variable "time_span" {
  type        = number
  description = "Billing time span"
  default     = 3600
}

variable "time_unit" {
  type        = string
  description = "Billing time unit"
  default     = "s"
}

variable "project_id" {
  type        = number
  description = "Tencent Cloud project ID"
  default     = 0
}

variable "master_count" {
  type        = number
  description = "Master node count"
  default     = 1
}

variable "core_count" {
  type        = number
  description = "Core node count"
  default     = 2
}

variable "node_spec" {
  type = object({
    mem_size     = optional(number, 8192)
    cpu          = optional(number, 4)
    disk_size    = optional(number, 100)
    disk_type    = optional(string, "CLOUD_PREMIUM")
    spec         = string
    storage_type = optional(number, 5)
    root_size    = optional(number, 50)
  })
  description = "Shared master/core resource spec"
}

variable "display_strategy" {
  type        = string
  description = "Console display strategy"
  default     = "clusterList"
}
''',
        '''
resource "tencentcloud_emr_cluster" "this" {
  product_id       = var.product_id
  display_strategy = var.display_strategy
  instance_name    = var.instance_name
  support_ha       = var.support_ha
  softwares        = var.softwares
  pay_mode         = var.pay_mode
  time_span        = var.time_span
  time_unit        = var.time_unit
  sg_id            = var.security_group_id
  tags             = local.default_tags

  vpc_settings = {
    vpc_id    = var.vpc_id
    subnet_id = var.subnet_id
  }

  login_settings = {
    password = var.password
  }

  placement = {
    zone       = var.availability_zone
    project_id = var.project_id
  }

  resource_spec {
    master_count = var.master_count
    core_count   = var.core_count

    master_resource_spec {
      mem_size     = var.node_spec.mem_size
      cpu          = var.node_spec.cpu
      disk_size    = var.node_spec.disk_size
      disk_type    = var.node_spec.disk_type
      spec         = var.node_spec.spec
      storage_type = var.node_spec.storage_type
      root_size    = var.node_spec.root_size
    }

    core_resource_spec {
      mem_size     = var.node_spec.mem_size
      cpu          = var.node_spec.cpu
      disk_size    = var.node_spec.disk_size
      disk_type    = var.node_spec.disk_type
      spec         = var.node_spec.spec
      storage_type = var.node_spec.storage_type
      root_size    = var.node_spec.root_size
    }
  }
}
''',
        '''
output "cluster_id" {
  description = "EMR cluster ID"
  value       = tencentcloud_emr_cluster.this.id
}
''',
        '''
variable "availability_zone" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "security_group_id" {
  type = string
}

variable "password" {
  type      = string
  sensitive = true
}

variable "node_spec_family" {
  type    = string
  default = "S5"
}

module "emr" {
  source = "../.."

  instance_name     = "basic-emr"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_group_id = var.security_group_id
  password          = var.password
  softwares         = ["zookeeper-3.6.1"]
  master_count      = 1
  core_count        = 2
  node_spec = {
    spec = "CVM.${var.node_spec_family}"
  }
  project     = "examples"
  environment = "basic"
}

output "cluster_id" {
  value = module.emr.cluster_id
}
''',
        '''
variable "availability_zone" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "security_group_id" {
  type = string
}

variable "password" {
  type      = string
  sensitive = true
}

variable "node_spec_family" {
  type    = string
  default = "S5"
}

module "emr" {
  source = "../.."

  instance_name     = "prod-emr"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_group_id = var.security_group_id
  password          = var.password
  softwares = [
    "zookeeper-3.6.1",
    "hadoop-3.2.2",
    "spark-3.2.2",
  ]
  support_ha   = 0
  master_count = 1
  core_count   = 3
  node_spec = {
    mem_size  = 16384
    cpu       = 8
    disk_size = 200
    disk_type = "CLOUD_SSD"
    spec      = "CVM.${var.node_spec_family}"
  }
  project     = "examples"
  environment = "complete"
}

output "cluster_id" {
  value = module.emr.cluster_id
}
''',
    )


def clickhouse() -> None:
    scaffold(
        "clickhouse",
        "# ClickHouse Module\n\nTencent Cloud TCHouse-C / ClickHouse (CDWCH) analytic warehouse.",
        '''
variable "instance_name" {
  type        = string
  description = "ClickHouse instance name"
}

variable "zone" {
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

variable "product_version" {
  type        = string
  description = "ClickHouse product version"
  default     = "21.8.12.29"
}

variable "charge_type" {
  type        = string
  description = "POSTPAID_BY_HOUR or PREPAID"
  default     = "POSTPAID_BY_HOUR"
}

variable "ha_flag" {
  type        = bool
  description = "High availability"
  default     = true
}

variable "ck_default_user_pwd" {
  type        = string
  description = "Default user password"
  sensitive   = true
  default     = null
}

variable "data_spec" {
  type = object({
    spec_name = string
    count     = number
    disk_size = number
  })
  description = "Data node specification"
  default = {
    spec_name = "SCH6"
    count     = 2
    disk_size = 300
  }
}

variable "common_spec" {
  type = object({
    spec_name = string
    count     = number
    disk_size = number
  })
  description = "ZK / common node specification (count must be 3 when set)"
  default = {
    spec_name = "SCH6"
    count     = 3
    disk_size = 300
  }
}

variable "renew_flag" {
  type        = number
  description = "PREPAID renew flag"
  default     = null
}

variable "time_span" {
  type        = number
  description = "PREPAID time span (months)"
  default     = null
}
''',
        '''
resource "tencentcloud_clickhouse_instance" "this" {
  instance_name       = var.instance_name
  zone                = var.zone
  vpc_id              = var.vpc_id
  subnet_id           = var.subnet_id
  product_version     = var.product_version
  charge_type         = var.charge_type
  ha_flag             = var.ha_flag
  ck_default_user_pwd = var.ck_default_user_pwd
  renew_flag          = var.renew_flag
  time_span           = var.time_span

  data_spec {
    spec_name = var.data_spec.spec_name
    count     = var.data_spec.count
    disk_size = var.data_spec.disk_size
  }

  dynamic "common_spec" {
    for_each = var.common_spec != null ? [var.common_spec] : []
    content {
      spec_name = common_spec.value.spec_name
      count     = common_spec.value.count
      disk_size = common_spec.value.disk_size
    }
  }
}
''',
        '''
output "instance_id" {
  description = "ClickHouse instance ID"
  value       = tencentcloud_clickhouse_instance.this.id
}
''',
        '''
variable "zone" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "password" {
  type      = string
  sensitive = true
}

module "clickhouse" {
  source = "../.."

  instance_name       = "basic-ch"
  zone                = var.zone
  vpc_id              = var.vpc_id
  subnet_id           = var.subnet_id
  ck_default_user_pwd = var.password
  ha_flag             = false
  data_spec = {
    spec_name = "SCH6"
    count     = 2
    disk_size = 200
  }
  common_spec = null
  project     = "examples"
  environment = "basic"
}

output "instance_id" {
  value = module.clickhouse.instance_id
}
''',
        '''
variable "zone" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "password" {
  type      = string
  sensitive = true
}

module "clickhouse" {
  source = "../.."

  instance_name       = "prod-ch"
  zone                = var.zone
  vpc_id              = var.vpc_id
  subnet_id           = var.subnet_id
  ck_default_user_pwd = var.password
  ha_flag             = true
  product_version     = "21.8.12.29"
  data_spec = {
    spec_name = "SCH6"
    count     = 2
    disk_size = 500
  }
  common_spec = {
    spec_name = "SCH6"
    count     = 3
    disk_size = 300
  }
  project     = "examples"
  environment = "complete"
}

output "instance_id" {
  value = module.clickhouse.instance_id
}
''',
    )


def oceanus() -> None:
    scaffold(
        "oceanus",
        "# Oceanus Module\n\nTencent Cloud Oceanus (Flink) stream computing: folders, jobs, and JAR resources.",
        '''
variable "work_space_id" {
  type        = string
  description = "Oceanus workspace SerialId"
}

variable "folders" {
  type = map(object({
    folder_name = string
    parent_id   = optional(string, "root")
    folder_type = optional(number, 0)
  }))
  description = "Map of Oceanus folders"
  default     = {}
}

variable "jobs" {
  type = map(object({
    name          = string
    job_type      = number
    cluster_type  = number
    cluster_id    = optional(string)
    cu_mem        = optional(number, 4)
    remark        = optional(string)
    folder_key    = optional(string)
    folder_id     = optional(string)
    flink_version = optional(string, "Flink-1.16")
  }))
  description = "Map of Oceanus jobs (1=SQL, 2=JAR; cluster_type 1=shared 2=exclusive)"
  default     = {}
}

variable "resources" {
  type = map(object({
    name                   = string
    resource_type          = optional(number, 1)
    remark                 = optional(string)
    resource_config_remark = optional(string)
    folder_key             = optional(string)
    folder_id              = optional(string)
    bucket                 = string
    path                   = string
    region                 = optional(string)
  }))
  description = "Map of Oceanus JAR/resources stored in COS"
  default     = {}
}
''',
        '''
resource "tencentcloud_oceanus_folder" "this" {
  for_each = var.folders

  folder_name   = each.value.folder_name
  parent_id     = each.value.parent_id
  folder_type   = each.value.folder_type
  work_space_id = var.work_space_id
}

resource "tencentcloud_oceanus_job" "this" {
  for_each = var.jobs

  name          = each.value.name
  job_type      = each.value.job_type
  cluster_type  = each.value.cluster_type
  cluster_id    = each.value.cluster_id
  cu_mem        = each.value.cu_mem
  remark        = each.value.remark
  flink_version = each.value.flink_version
  work_space_id = var.work_space_id
  folder_id = coalesce(
    each.value.folder_id,
    try(tencentcloud_oceanus_folder.this[each.value.folder_key].id, null)
  )
}

resource "tencentcloud_oceanus_resource" "this" {
  for_each = var.resources

  name                   = each.value.name
  resource_type          = each.value.resource_type
  remark                 = each.value.remark
  resource_config_remark = each.value.resource_config_remark
  work_space_id          = var.work_space_id
  folder_id = coalesce(
    each.value.folder_id,
    try(tencentcloud_oceanus_folder.this[each.value.folder_key].id, null)
  )

  resource_loc {
    storage_type = 1
    param {
      bucket = each.value.bucket
      path   = each.value.path
      region = each.value.region
    }
  }
}
''',
        '''
output "folder_ids" {
  description = "Map of folder keys to IDs"
  value       = { for k, v in tencentcloud_oceanus_folder.this : k => v.id }
}

output "job_ids" {
  description = "Map of job keys to IDs"
  value       = { for k, v in tencentcloud_oceanus_job.this : k => v.id }
}

output "resource_ids" {
  description = "Map of resource keys to IDs"
  value       = { for k, v in tencentcloud_oceanus_resource.this : k => v.id }
}
''',
        '''
variable "work_space_id" {
  type = string
}

module "oceanus" {
  source = "../.."

  work_space_id = var.work_space_id
  folders = {
    app = {
      folder_name = "basic-app"
    }
  }
  jobs = {
    demo = {
      name         = "basic-sql-job"
      job_type     = 1
      cluster_type = 1
      folder_key   = "app"
    }
  }
  project     = "examples"
  environment = "basic"
}

output "job_ids" {
  value = module.oceanus.job_ids
}
''',
        '''
variable "work_space_id" {
  type = string
}

variable "cluster_id" {
  type = string
}

variable "cos_bucket" {
  type = string
}

module "oceanus" {
  source = "../.."

  work_space_id = var.work_space_id
  folders = {
    prod = {
      folder_name = "prod-jobs"
    }
  }
  jobs = {
    orders = {
      name          = "prod-orders-sql"
      job_type      = 1
      cluster_type  = 2
      cluster_id    = var.cluster_id
      cu_mem        = 8
      folder_key    = "prod"
      flink_version = "Flink-1.16"
      remark        = "Orders stream"
    }
  }
  resources = {
    udf = {
      name   = "prod-udf"
      bucket = var.cos_bucket
      path   = "OceanusResource/udf.jar"
      region = var.region
      folder_key = "prod"
    }
  }
  project     = "examples"
  environment = "complete"
}

output "job_ids" {
  value = module.oceanus.job_ids
}

output "resource_ids" {
  value = module.oceanus.resource_ids
}
''',
    )


def dlc() -> None:
    scaffold(
        "dlc",
        "# DLC Module\n\nTencent Cloud Data Lake Compute (Spark / Presto virtual engines).",
        '''
variable "data_engine_name" {
  type        = string
  description = "Virtual cluster / engine name"
}

variable "engine_type" {
  type        = string
  description = "spark or presto"
  default     = "spark"
}

variable "cluster_type" {
  type        = string
  description = "spark_cu / spark_private / presto_cu / presto_private"
  default     = "spark_cu"
}

variable "mode" {
  type        = number
  description = "Engine mode"
  default     = 1
}

variable "auto_resume" {
  type        = bool
  description = "Auto resume"
  default     = false
}

variable "size" {
  type        = number
  description = "CU size"
  default     = 16
}

variable "min_clusters" {
  type        = number
  description = "Min clusters"
  default     = 1
}

variable "max_clusters" {
  type        = number
  description = "Max clusters"
  default     = 1
}

variable "cidr_block" {
  type        = string
  description = "Engine CIDR"
  default     = "10.255.0.0/16"
}

variable "message" {
  type        = string
  description = "Description"
  default     = "Managed by Terraform"
}

variable "image_version_name" {
  type        = string
  description = "Image version name"
  default     = "Standard-S 1.1"
}

variable "engine_exec_type" {
  type        = string
  description = "BATCH or SQL"
  default     = "BATCH"
}

variable "engine_generation" {
  type        = string
  description = "Native or SuperSQL"
  default     = "Native"
}

variable "session_resource_template" {
  type = object({
    driver_size          = optional(string, "medium")
    executor_size        = optional(string, "medium")
    executor_nums        = optional(number, 1)
    executor_max_numbers = optional(number, 7)
  })
  description = "Spark session template"
  default = {
    driver_size          = "medium"
    executor_size        = "medium"
    executor_nums        = 1
    executor_max_numbers = 7
  }
}
''',
        '''
resource "tencentcloud_dlc_data_engine" "this" {
  engine_type        = var.engine_type
  data_engine_name   = var.data_engine_name
  cluster_type       = var.cluster_type
  mode               = var.mode
  auto_resume        = var.auto_resume
  size               = var.size
  min_clusters       = var.min_clusters
  max_clusters       = var.max_clusters
  cidr_block         = var.cidr_block
  message            = var.message
  image_version_name = var.image_version_name
  engine_exec_type   = var.engine_exec_type
  engine_generation  = var.engine_generation

  dynamic "session_resource_template" {
    for_each = var.session_resource_template != null ? [var.session_resource_template] : []
    content {
      driver_size          = session_resource_template.value.driver_size
      executor_size        = session_resource_template.value.executor_size
      executor_nums        = session_resource_template.value.executor_nums
      executor_max_numbers = session_resource_template.value.executor_max_numbers
    }
  }

  dynamic "tags" {
    for_each = local.default_tags
    content {
      tag_key   = tags.key
      tag_value = tags.value
    }
  }
}
''',
        '''
output "data_engine_id" {
  description = "DLC data engine ID"
  value       = try(tencentcloud_dlc_data_engine.this.data_engine_id, tencentcloud_dlc_data_engine.this.id)
}

output "id" {
  description = "Resource ID"
  value       = tencentcloud_dlc_data_engine.this.id
}
''',
        '''
module "dlc" {
  source = "../.."

  data_engine_name = "basic-dlc"
  size             = 16
  project          = "examples"
  environment      = "basic"
}

output "data_engine_id" {
  value = module.dlc.data_engine_id
}
''',
        '''
module "dlc" {
  source = "../.."

  data_engine_name   = "prod-dlc"
  engine_type        = "spark"
  cluster_type       = "spark_cu"
  size               = 64
  min_clusters       = 1
  max_clusters       = 3
  auto_resume        = true
  image_version_name = "Standard-S 1.1"
  engine_exec_type   = "BATCH"
  session_resource_template = {
    driver_size          = "large"
    executor_size        = "large"
    executor_nums        = 2
    executor_max_numbers = 16
  }
  project     = "examples"
  environment = "complete"
}

output "data_engine_id" {
  value = module.dlc.data_engine_id
}
''',
    )


def scf() -> None:
    scaffold(
        "scf",
        "# SCF Module\n\nServerless Cloud Function — event / AI inference glue / lightweight APIs.",
        '''
variable "functions" {
  type = map(object({
    name              = string
    handler           = string
    runtime           = string
    description       = optional(string, "Managed by Terraform")
    mem_size          = optional(number, 128)
    timeout           = optional(number, 3)
    namespace         = optional(string, "default")
    zip_file          = optional(string)
    cos_bucket_name   = optional(string)
    cos_object_name   = optional(string)
    cos_bucket_region = optional(string)
    vpc_id            = optional(string)
    subnet_id         = optional(string)
    enable_public_net = optional(bool, false)
    environment       = optional(map(string), {})
    tags              = optional(map(string), {})
  }))
  description = "Map of SCF functions (provide zip_file or COS location)"
  default     = {}
}
''',
        '''
resource "tencentcloud_scf_function" "this" {
  for_each = var.functions

  name              = each.value.name
  handler           = each.value.handler
  runtime           = each.value.runtime
  description       = each.value.description
  mem_size          = each.value.mem_size
  timeout           = each.value.timeout
  namespace         = each.value.namespace
  zip_file          = each.value.zip_file
  cos_bucket_name   = each.value.cos_bucket_name
  cos_object_name   = each.value.cos_object_name
  cos_bucket_region = each.value.cos_bucket_region
  vpc_id            = each.value.vpc_id
  subnet_id         = each.value.subnet_id
  enable_public_net = each.value.enable_public_net
  tags              = merge(local.default_tags, each.value.tags)

  dynamic "environment" {
    for_each = length(each.value.environment) > 0 ? [1] : []
    content {
      variables = each.value.environment
    }
  }
}
''',
        '''
output "function_ids" {
  description = "Map of function keys to IDs"
  value       = { for k, v in tencentcloud_scf_function.this : k => v.id }
}

output "function_names" {
  description = "Map of function keys to names"
  value       = { for k, v in tencentcloud_scf_function.this : k => v.name }
}
''',
        '''
variable "zip_file" {
  type = string
}

module "scf" {
  source = "../.."

  functions = {
    hello = {
      name     = "basic-hello"
      handler  = "index.main_handler"
      runtime  = "Python3.9"
      zip_file = var.zip_file
      mem_size = 128
    }
  }
  project     = "examples"
  environment = "basic"
}

output "function_ids" {
  value = module.scf.function_ids
}
''',
        '''
variable "zip_file" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

module "scf" {
  source = "../.."

  functions = {
    api = {
      name              = "prod-api"
      handler           = "index.main_handler"
      runtime           = "Python3.9"
      zip_file          = var.zip_file
      mem_size          = 512
      timeout           = 30
      vpc_id            = var.vpc_id
      subnet_id         = var.subnet_id
      enable_public_net = false
      environment = {
        ENV = "production"
      }
    }
  }
  project     = "examples"
  environment = "complete"
}

output "function_ids" {
  value = module.scf.function_ids
}
''',
    )


def ai_docs() -> None:
    base = ROOT / "ai"
    write(
        base / "README.md",
        """# AI / LLM Module Notes

腾讯云 **TI-ONE / 混元 / TokenHub** 目前 **没有** 与 CVM/VPC 同级的一等 Terraform 资源覆盖（训练任务、Notebook、Token 网关多为控制台 / API）。

企业 AI/LLM 落地推荐组合：

| 能力 | 推荐方案 | 本仓库模块 |
|------|----------|------------|
| 模型训练 / 微调 | TI-ONE 控制台或 API；GPU 资源可用 CVM/TKE | [`../cvm`](../cvm) [`../tke`](../tke) [`../cfs`](../cfs) |
| 推理服务 | TKE GPU + TCR 镜像；或 SCF 轻量推理 | [`../tke`](../tke) [`../tcr`](../tcr) [`../scf`](../scf) |
| 向量 / 检索 | Elasticsearch / 自建向量库 | [`../elasticsearch`](../elasticsearch) |
| 特征 / 数仓 | EMR / DLC / ClickHouse | [`../emr`](../emr) [`../dlc`](../dlc) [`../clickhouse`](../clickhouse) |
| 流式特征 | Oceanus + CKafka | [`../oceanus`](../oceanus) [`../ckafka`](../ckafka) |
| 密钥与权限 | CAM + KMS | [`../cam`](../cam) [`../kms`](../kms) |

## 推荐架构

```text
数据入湖 (COS/CFS) → EMR/DLC 特征
                   → Oceanus 实时特征
模型产物 → TCR
在线推理 → TKE GPU Deployment + CLB / API Gateway
可选网关 → 混元 / TokenHub（控制台开通）
观测 → CLS + APM + Monitor
```

## Examples

- [`examples/basic`](./examples/basic) — 文档化最小 LLM 推理依赖清单
- [`examples/complete`](./examples/complete) — 企业级 AI 数据+推理栈模块引用示意
""",
    )
    write(
        base / "examples/basic/README.md",
        """# Basic AI / LLM pattern

Minimal dependencies for an LLM inference demo:

1. VPC + Security Group
2. TCR (model/runtime image)
3. TKE GPU node pool (or CVM with GPU)
4. CLS + APM for observability

Use modules: `vpc`, `security-group`, `tcr`, `tke`, `cls`, `apm`.
TI-ONE / Hunyuan API keys stay in Secrets Manager (`kms`) or CI secrets.
""",
    )
    write(
        base / "examples/complete/README.md",
        """# Complete AI / LLM enterprise pattern

```text
COS/CFS datasets
  → EMR / DLC (batch features)
  → Oceanus + CKafka (streaming features)
  → ClickHouse / ES (analytics / retrieval)
Model artifacts → TCR
Serving → TKE GPU + CLB
Glue → SCF
Observability → CLS + APM + Monitor
Secrets → KMS / CAM
```

Wire via Terragrunt `complete` stack units plus TI-ONE/TokenHub console for managed LLM APIs.
""",
    )


def main() -> None:
    emr()
    clickhouse()
    oceanus()
    dlc()
    scf()
    ai_docs()


if __name__ == "__main__":
    main()
