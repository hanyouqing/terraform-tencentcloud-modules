variable "name" {
  type        = string
  description = "TCR instance name"
}

variable "instance_type" {
  type        = string
  description = "basic / standard / premium"
  default     = "basic"

  validation {
    condition     = contains(["basic", "standard", "premium"], var.instance_type)
    error_message = "instance_type must be basic, standard, or premium."
  }
}

variable "open_public_operation" {
  type        = bool
  description = "Enable public network access"
  default     = false
}

variable "security_policies" {
  type = list(object({
    cidr_block  = string
    description = optional(string, "")
  }))
  description = "Public access allowlist when open_public_operation is true"
  default     = []
}

variable "namespaces" {
  type = map(object({
    is_public      = optional(bool, false)
    is_auto_scan   = optional(bool, false)
    is_prevent_vul = optional(bool, false)
    severity       = optional(string, "medium")
  }))
  description = "Map of TCR namespaces"
  default     = {}
}

variable "repositories" {
  type = map(object({
    namespace_key = string
    brief_desc    = optional(string, "")
    description   = optional(string, "Managed by Terraform")
  }))
  description = "Map of TCR repositories"
  default     = {}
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
