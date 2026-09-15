variable "dnspod_records" {
  type = map(object({
    domain      = string
    sub_domain  = optional(string, "@")
    record_type = string
    record_line = optional(string, "默认")
    value       = string
    ttl         = optional(number, 600)
    mx          = optional(number, null)
    status      = optional(string, "ENABLE")
    remark      = optional(string, null)
    weight      = optional(number, null)
  }))
  description = "Map of public DNSPod records"
  default     = {}
}

variable "private_zones" {
  type = map(object({
    domain               = string
    remark               = optional(string, "Managed by Terraform")
    dns_forward_status   = optional(string, "DISABLED")
    cname_speedup_status = optional(string, "ENABLED")
    vpc_bindings = optional(list(object({
      region      = string
      uniq_vpc_id = string
    })), [])
  }))
  description = "Map of private DNS zones"
  default     = {}
}

variable "private_records" {
  type = map(object({
    zone_key     = string
    sub_domain   = string
    record_type  = string
    record_value = string
    ttl          = optional(number, 300)
    weight       = optional(number, null)
    mx           = optional(number, null)
    status       = optional(string, "enabled")
  }))
  description = "Map of private DNS records (zone_key references private_zones)"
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
