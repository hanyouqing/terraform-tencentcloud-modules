variable "saas_domains" {
  type = map(object({
    instance_id     = string
    domain          = string
    upstream_type   = optional(number, 0)
    src_list        = optional(list(string), [])
    upstream_domain = optional(string, null)
    load_balance    = optional(string, "0")
    weights         = optional(list(number), [])
    is_cdn          = optional(number, 0)
    https_rewrite   = optional(number, 0)
    status          = optional(number, 1)
    ports = list(object({
      port              = string
      protocol          = string
      upstream_port     = string
      upstream_protocol = string
    }))
  }))
  description = "Map of WAF SaaS domains"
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
