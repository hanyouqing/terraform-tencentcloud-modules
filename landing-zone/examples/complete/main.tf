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

  create_members = {
    security = {
      name           = "lz-security"
      node_key       = "security"
      permission_ids = [1, 2, 4]
      remark         = "Security account"
    }
    shared = {
      name           = "lz-shared"
      node_key       = "shared"
      permission_ids = [1, 2, 4]
      remark         = "Shared services account"
    }
  }

  member_identity_attachments = {
    security-admin = {
      policy_name  = "lz-security-admin"
      identity_key = "org-admin"
      member_keys  = ["security"]
    }
  }

  project     = "examples"
  environment = "complete"
}

output "node_ids" {
  value = module.landing_zone.node_ids
}

output "member_uins" {
  value = module.landing_zone.member_uins
}

output "identity_ids" {
  value = module.landing_zone.identity_ids
}
