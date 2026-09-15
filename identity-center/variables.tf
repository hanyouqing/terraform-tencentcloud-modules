variable "zone_id" {
  type        = string
  description = "Identity Center zone ID (z-xxxxxxxx)"

  validation {
    condition     = length(trimspace(var.zone_id)) > 0
    error_message = "zone_id is required (Identity Center space id, e.g. z-xxxxxxxx)."
  }
}

variable "external_saml_provider" {
  type = object({
    sso_status                = optional(string, "Enabled")
    encoded_metadata_document = optional(string)
    entity_id                 = optional(string)
    login_url                 = optional(string)
    x509_certificate          = optional(string)
  })
  description = "External SAML IdP for Identity Center. Prefer encoded_metadata_document from enterprise IdP."
  default     = null
}

variable "users" {
  type = map(object({
    user_name    = string
    description  = optional(string)
    display_name = optional(string)
    email        = optional(string)
    first_name   = optional(string)
    last_name    = optional(string)
    user_status  = optional(string, "Enabled")
  }))
  description = "Map of CIC users"
  default     = {}
}

variable "groups" {
  type = map(object({
    group_name  = string
    description = optional(string)
    group_type  = optional(string, "Manual")
  }))
  description = "Map of CIC groups"
  default     = {}
}

variable "user_group_attachments" {
  type = map(object({
    user_key  = optional(string)
    user_id   = optional(string)
    group_key = optional(string)
    group_id  = optional(string)
  }))
  description = "Attach users to groups (prefer keys from users/groups maps)"
  default     = {}

  validation {
    condition = alltrue([
      for k, v in var.user_group_attachments :
      (v.user_key != null || v.user_id != null) && (v.group_key != null || v.group_id != null)
    ])
    error_message = "Each user_group_attachment needs user_key|user_id and group_key|group_id."
  }
}

variable "role_configurations" {
  type = map(object({
    role_configuration_name = string
    description             = optional(string)
    relay_state             = optional(string)
    session_duration        = optional(number, 3600)
    policy_ids              = optional(list(number), [])
    custom_policies = optional(map(object({
      document = string
    })), {})
  }))
  description = "Permission sets (role configurations) with preset policy IDs and/or custom policy documents"
  default     = {}
}

variable "role_assignments" {
  type = map(object({
    principal_type         = string
    principal_key          = optional(string)
    principal_id           = optional(string)
    role_configuration_key = optional(string)
    role_configuration_id  = optional(string)
    target_type            = string
    target_uin             = number
    deprovision_strategy   = optional(string)
  }))
  description = "Assign role configurations to CIC users/groups on org accounts"
  default     = {}

  validation {
    condition = alltrue([
      for k, v in var.role_assignments :
      contains(["User", "Group"], v.principal_type)
      && contains(["ManagerUin", "MemberUin"], v.target_type)
      && (v.principal_key != null || v.principal_id != null)
      && (v.role_configuration_key != null || v.role_configuration_id != null)
    ])
    error_message = "role_assignments require principal User|Group, target ManagerUin|MemberUin, and principal/role refs."
  }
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
