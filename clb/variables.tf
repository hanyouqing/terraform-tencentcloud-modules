variable "clb_name" {
  type        = string
  description = "CLB instance name"
}

variable "network_type" {
  type        = string
  description = "OPEN or INTERNAL"
  default     = "INTERNAL"

  validation {
    condition     = contains(["OPEN", "INTERNAL"], var.network_type)
    error_message = "network_type must be OPEN or INTERNAL."
  }
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID (required for INTERNAL)"
  default     = null
}

variable "project_id" {
  type        = number
  description = "Project ID"
  default     = 0
}

variable "security_groups" {
  type        = list(string)
  description = "Security group IDs"
  default     = []
}

variable "internet_bandwidth_max_out" {
  type        = number
  description = "Max outbound bandwidth for OPEN CLB"
  default     = 10
}

variable "internet_charge_type" {
  type        = string
  description = "TRAFFIC_POSTPAID_BY_HOUR or BANDWIDTH_POSTPAID_BY_HOUR"
  default     = "TRAFFIC_POSTPAID_BY_HOUR"
}

variable "sla_type" {
  type        = string
  description = "Performance specification (e.g. clb.c2.medium). Empty uses shared."
  default     = null
}

variable "listeners" {
  type = map(object({
    protocol                  = string
    port                      = number
    listener_name             = optional(string, null)
    scheduler                 = optional(string, "WRR")
    session_expire_time       = optional(number, 0)
    health_check              = optional(bool, true)
    health_check_type         = optional(string, null)
    health_check_port         = optional(number, null)
    health_check_interval     = optional(number, 5)
    health_check_health_num   = optional(number, 3)
    health_check_unhealth_num = optional(number, 3)
    certificate_id            = optional(string, null)
    sni_switch                = optional(bool, false)
  }))
  description = "Map of CLB listeners"
  default     = {}
}

variable "targets" {
  type = map(object({
    listener_key = string
    instance_id  = optional(string, null)
    eni_ip       = optional(string, null)
    port         = number
    weight       = optional(number, 10)
  }))
  description = "Backend targets attached to listeners"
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
