variable "alarm_policies" {
  type = map(object({
    policy_name  = string
    monitor_type = optional(string, "MT_QCE")
    enable       = optional(bool, true)
    namespace    = string
    notice_ids   = optional(list(string), [])
    conditions = list(object({
      metric_name      = string
      operator         = string
      value            = string
      period           = optional(number, 60)
      continue_period  = optional(number, 5)
      notice_frequency = optional(number, 3600)
    }))
  }))
  description = "Map of Cloud Monitor alarm policies"
  default     = {}
}

variable "notice_name" {
  type        = string
  description = "Optional notice template name"
  default     = null
}

variable "notice_user_ids" {
  type        = list(string)
  description = "User IDs for notice template"
  default     = []
}

variable "notice_channels" {
  type        = list(string)
  description = "Channels: EMAIL, SMS, SITE, CALL, WECHAT, etc."
  default     = ["EMAIL", "SMS"]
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
