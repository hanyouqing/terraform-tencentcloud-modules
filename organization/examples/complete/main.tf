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
    security  = { name = "Security" }
    shared    = { name = "Shared" }
    workloads = { name = "Workloads" }
    prod = {
      name       = "Prod"
      parent_key = "workloads"
    }
    nonprod = {
      name       = "NonProd"
      parent_key = "workloads"
    }
  }

  members = {
    security = {
      name           = "lz-security"
      node_key       = "security"
      permission_ids = [1, 2, 4]
      remark         = "Security & logging account"
    }
    shared = {
      name           = "lz-shared"
      node_key       = "shared"
      permission_ids = [1, 2, 4]
      remark         = "Shared networking / DNS / TCR"
    }
  }

  identities = {
    org-admin = {
      identity_alias_name = "OrganizationAdmin"
      description         = "Admin access into member accounts"
      identity_policies = [{
        policy_type = 2
        policy_id   = 1
        policy_name = "AdministratorAccess"
      }]
    }
    org-readonly = {
      identity_alias_name = "OrganizationReadOnly"
      description         = "Read-only access into member accounts"
      identity_policies = [{
        policy_type = 2
        policy_id   = 3
        policy_name = "ReadOnlyAccess"
      }]
    }
  }

  manage_policies = {
    baseline-guardrail = {
      name        = "LandingZoneBaseline"
      description = "Baseline SCP for workload OUs"
      type        = "SERVICE_CONTROL_POLICY"
      content = jsonencode({
        version = "2.0"
        statement = [
          {
            effect = "deny"
            action = [
              "cam:DeleteUser",
              "cam:DeleteRole",
              "organization:QuitOrganization",
            ]
            resource = ["*"]
          }
        ]
      })
    }
  }

  policy_targets = {
    workloads-baseline = {
      policy_key  = "baseline-guardrail"
      target_type = "NODE"
      node_key    = "workloads"
    }
  }

  member_identity_attachments = {
    security-admin = {
      policy_name  = "lz-security-admin"
      identity_key = "org-admin"
      member_keys  = ["security"]
      description  = "Admin identity on security account"
    }
  }

  project     = "examples"
  environment = "complete"
}

output "node_ids" {
  value = module.organization.node_ids
}

output "member_uins" {
  value = module.organization.member_uins
}

output "identity_ids" {
  value = module.organization.identity_ids
}

output "manage_policy_ids" {
  value = module.organization.manage_policy_ids
}
