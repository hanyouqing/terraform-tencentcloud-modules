variable "disks" {
  type = map(object({
    availability_zone      = string
    storage_size           = number
    storage_type           = optional(string, "CLOUD_PREMIUM")
    encrypt                = optional(bool, true)
    disk_name              = optional(string, null)
    charge_type            = optional(string, "POSTPAID_BY_HOUR")
    snapshot_id            = optional(string, null)
    throughput_performance = optional(number, null)
    attach_instance_id     = optional(string, null)
  }))
  description = "Map of CBS disks to create"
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
