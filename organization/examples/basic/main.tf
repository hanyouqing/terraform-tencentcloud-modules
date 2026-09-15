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

variable "root_node_id" {
  type        = number
  description = "Organization root / parent node ID"
}

module "organization" {
  source = "../.."

  root_node_id = var.root_node_id

  nodes = {
    security  = { name = "Security", remark = "Security / audit OU" }
    shared    = { name = "Shared", remark = "Shared services OU" }
    workloads = { name = "Workloads", remark = "Application OU" }
  }

  project     = "examples"
  environment = "basic"
}

output "node_ids" {
  value = module.organization.node_ids
}
