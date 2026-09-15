variable "keys" {
  type = map(object({
    alias                         = string
    description                   = optional(string, "Managed by Terraform")
    key_usage                     = optional(string, "ENCRYPT_DECRYPT")
    is_enabled                    = optional(bool, true)
    pending_delete_window_in_days = optional(number, 7)
    rotation_enabled              = optional(bool, true)
    tags                          = optional(map(string), {})
  }))
  description = "Map of CMK keys"
  default     = {}
}

variable "secrets" {
  type = map(object({
    secret_name             = string
    description             = optional(string, "Managed by Terraform")
    secret_type             = optional(number, 0)
    kms_key_id              = optional(string, null)
    recovery_window_in_days = optional(number, 7)
    is_enabled              = optional(bool, true)
    secret_string           = optional(string, null)
  }))
  description = "Map of SSM secrets. Treat secret_string as confidential; do not commit real values."
  default     = {}
}

variable "project" {
  type        = string
  description = "Project name for tagging"
  default     = "tencentcloud-modules"
}

variable "environment" {
  type        = string
  description = "Environment name for tagging (e.g. development, staging, production)"
  default     = "development"
}

variable "tags" {
  type        = map(string)
  description = "Additional tags applied to all resources"
  default     = {}
}
