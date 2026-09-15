variable "domains" {
  type = map(object({
    domain                = string
    service_type          = optional(string, "web")
    area                  = optional(string, "mainland")
    origin_type           = string
    origin_list           = list(string)
    origin_pull_protocol  = optional(string, "follow")
    https_switch          = optional(string, "off")
    http2_switch          = optional(string, "off")
    force_redirect_switch = optional(string, "off")
    force_redirect_type   = optional(string, "https")
    range_origin_switch   = optional(string, "off")
  }))
  description = "Map of CDN domains"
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
