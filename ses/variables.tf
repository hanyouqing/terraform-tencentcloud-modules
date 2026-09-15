variable "domains" {
  type = map(object({
    email_identity = string
    dkim_option    = optional(number, 1)
  }))
  description = "Map of SES sender domains"
  default     = {}
}

variable "email_addresses" {
  type = map(object({
    email_address     = string
    email_sender_name = optional(string, null)
    smtp_password     = optional(string, null)
  }))
  description = "Map of SES sender email addresses"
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
