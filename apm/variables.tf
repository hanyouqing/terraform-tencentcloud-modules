variable "name" {
  type        = string
  description = "APM business system name"
}

variable "description" {
  type        = string
  description = "Description"
  default     = "Managed by Terraform"
}

variable "trace_duration" {
  type        = number
  description = "Trace retention days"
  default     = 15
}

variable "span_daily_counters" {
  type        = number
  description = "Daily span quota (0 = unlimited / default)"
  default     = 0
}

variable "pay_mode" {
  type        = number
  description = "0 pay-as-you-go, 1 prepaid (whitelist)"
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
