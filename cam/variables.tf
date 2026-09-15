variable "roles" {
  type = map(object({
    description        = optional(string, "Managed by Terraform")
    console_login      = optional(bool, false)
    session_duration   = optional(number, 7200)
    document           = string
    policy_names       = optional(list(string), [])
    custom_policy_keys = optional(list(string), [])
  }))
  description = "Map of CAM roles. document is the trust policy JSON. custom_policy_keys references keys in custom_policies."
  default     = {}
}

variable "users" {
  type = map(object({
    remark              = optional(string, "")
    console_login       = optional(bool, false)
    use_api             = optional(bool, true)
    need_reset_password = optional(bool, true)
    email               = optional(string, null)
    phone_num           = optional(string, null)
    country_code        = optional(string, "86")
    force_delete        = optional(bool, false)
    policy_names        = optional(list(string), [])
  }))
  description = "Map of CAM users (prefer roles / SSO over long-lived users)"
  default     = {}
}

variable "groups" {
  type = map(object({
    remark             = optional(string, "")
    user_keys          = optional(list(string), [])
    user_names         = optional(list(string), [])
    policy_names       = optional(list(string), [])
    custom_policy_keys = optional(list(string), [])
  }))
  description = "Map of CAM groups with membership and policy attachments"
  default     = {}
}

variable "custom_policies" {
  type = map(object({
    description = optional(string, "Managed by Terraform")
    document    = string
  }))
  description = "Map of custom CAM policies"
  default     = {}
}

variable "saml_providers" {
  type = map(object({
    description = optional(string, "Managed by Terraform")
    meta_data   = string
  }))
  description = "Map of CAM SAML identity providers (IdP metadata, usually Base64 XML)"
  default     = {}
}

variable "oidc_sso" {
  type = object({
    authorization_endpoint = string
    client_id              = string
    identity_key           = string
    identity_url           = string
    mapping_filed          = string
    response_mode          = optional(string, "form_post")
    response_type          = optional(string, "id_token")
    scope                  = optional(list(string), ["openid", "email"])
  })
  description = "Account-level CAM user OIDC SSO (singleton). null to skip. Contains secrets — do not commit."
  default     = null
}

variable "role_sso" {
  type = map(object({
    identity_url    = string
    identity_key    = string
    client_ids      = list(string)
    description     = optional(string, "Managed by Terraform")
    auto_rotate_key = optional(number, 0)
  }))
  description = "OIDC federated identity providers for CAM role SSO (AssumeRoleWithWebIdentity). Contains secrets — do not commit."
  default     = {}
}

variable "user_saml_config" {
  type = object({
    saml_metadata_document = string
    auxiliary_domain       = optional(string)
    metadata_document_file = optional(string)
  })
  description = "Account-level CAM user SAML SSO config (singleton). null to skip. Contains secrets — do not commit."
  default     = null
}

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
