variable "instances" {
  type = map(object({
    instance_name        = string
    bundle_id            = string
    blueprint_id         = string
    zone                 = optional(string, null)
    period               = optional(number, 1)
    renew_flag           = optional(string, "NOTIFY_AND_MANUAL_RENEW")
    firewall_template_id = optional(string, null)
  }))
  description = "Map of Lighthouse instances"
}

variable "create_firewall_template" {
  type        = bool
  description = "Create an empty firewall template and attach to instances without an explicit template"
  default     = true
}

variable "firewall_template_name" {
  type        = string
  description = "Firewall template name"
  default     = "tf-lighthouse-fw"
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
