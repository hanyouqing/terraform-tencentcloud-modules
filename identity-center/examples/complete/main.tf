variable "region" {
  type    = string
  default = "ap-guangzhou"
}

variable "zone_id" {
  type = string
}

variable "saml_metadata_base64" {
  type      = string
  sensitive = true
}

variable "member_uin" {
  type        = number
  description = "Target member account UIN for role assignment"
}

variable "readonly_policy_ids" {
  type        = list(number)
  description = "Preset CAM policy IDs for the read-only permission set"
  default     = []
}

module "identity_center" {
  source = "../.."

  zone_id = var.zone_id

  external_saml_provider = {
    sso_status                = "Enabled"
    encoded_metadata_document = var.saml_metadata_base64
  }

  users = {
    alice = {
      user_name    = "alice"
      display_name = "Alice Admin"
      email        = "alice@example.com"
      user_status  = "Enabled"
    }
  }

  groups = {
    platform-admins = {
      group_name  = "platform-admins"
      description = "Platform administrators"
    }
  }

  user_group_attachments = {
    alice-admins = {
      user_key  = "alice"
      group_key = "platform-admins"
    }
  }

  role_configurations = {
    readonly = {
      role_configuration_name = "OrgReadOnly"
      description             = "Read-only across member accounts"
      session_duration        = 7200
      policy_ids              = var.readonly_policy_ids
      custom_policies = {
        deny-iam-write = {
          document = jsonencode({
            version = "2.0"
            statement = [{
              effect   = "deny"
              action   = ["cam:CreateUser", "cam:DeleteUser", "cam:AttachUserPolicy"]
              resource = ["*"]
            }]
          })
        }
      }
    }
  }

  role_assignments = {
    admins-on-member = {
      principal_type         = "Group"
      principal_key          = "platform-admins"
      role_configuration_key = "readonly"
      target_type            = "MemberUin"
      target_uin             = var.member_uin
    }
  }

  project     = "examples"
  environment = "complete"
}

output "acs_url" {
  value = module.identity_center.acs_url
}

output "user_ids" {
  value = module.identity_center.user_ids
}

output "group_ids" {
  value = module.identity_center.group_ids
}

output "role_assignment_ids" {
  value = module.identity_center.role_assignment_ids
}
