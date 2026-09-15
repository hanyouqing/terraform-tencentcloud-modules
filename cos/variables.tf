variable "buckets" {
  type = map(object({
    bucket                     = string
    acl                        = optional(string, "private")
    versioning_enable          = optional(bool, true)
    encryption_algorithm       = optional(string, "AES256")
    force_clean                = optional(bool, false)
    multi_az                   = optional(bool, false)
    enable_intelligent_tiering = optional(bool, false)
    lifecycle_rules = optional(list(object({
      id                                 = optional(string, null)
      filter_prefix                      = optional(string, "")
      expiration_days                    = optional(number, null)
      noncurrent_version_expiration_days = optional(number, null)
      transition = optional(list(object({
        days          = number
        storage_class = string
      })), [])
    })), [])
  }))
  description = "Map of COS buckets. bucket format: name-appid"

  validation {
    condition = alltrue([
      for b in values(var.buckets) : contains(["private", "public-read", "public-read-write"], b.acl)
    ])
    error_message = "acl must be private, public-read, or public-read-write."
  }

  validation {
    condition = alltrue([
      for b in values(var.buckets) : contains(["AES256", "KMS", "SM4"], b.encryption_algorithm)
    ])
    error_message = "encryption_algorithm must be AES256, KMS, or SM4."
  }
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
