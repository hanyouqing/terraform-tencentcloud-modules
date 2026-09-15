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
  type = number
}

module "landing_zone" {
  source = "../.."

  root_node_id        = var.root_node_id
  enable_baseline_scp = true
  create_members      = {}
  project             = "examples"
  environment         = "basic"
}

output "node_ids" {
  value = module.landing_zone.node_ids
}
