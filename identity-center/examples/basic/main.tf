variable "region" {
  type    = string
  default = "ap-guangzhou"
}

variable "zone_id" {
  type        = string
  description = "Identity Center zone ID"
}

variable "saml_metadata_base64" {
  type        = string
  description = "Base64-encoded IdP metadata XML"
  sensitive   = true
}

variable "admin_policy_ids" {
  type        = list(number)
  description = "Preset CAM policy IDs to attach to the OrgAdministrator permission set (look up in console)"
  default     = []
}

module "identity_center" {
  source = "../.."

  zone_id = var.zone_id

  external_saml_provider = {
    sso_status                = "Enabled"
    encoded_metadata_document = var.saml_metadata_base64
  }

  role_configurations = {
    admin = {
      role_configuration_name = "OrgAdministrator"
      description             = "Full admin via Identity Center"
      session_duration        = 3600
      policy_ids              = var.admin_policy_ids
    }
  }

  project     = "examples"
  environment = "basic"
}

output "acs_url" {
  value = module.identity_center.acs_url
}

output "role_configuration_ids" {
  value = module.identity_center.role_configuration_ids
}
