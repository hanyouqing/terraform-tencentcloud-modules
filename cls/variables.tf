variable "logsets" {
  type = map(object({
    logset_name = string
    tags        = optional(map(string), {})
  }))
  description = "Map of CLS logsets"
  default     = {}
}

variable "topics" {
  type = map(object({
    logset_key           = string
    topic_name           = string
    auto_split           = optional(bool, true)
    max_split_partitions = optional(number, 50)
    partition_count      = optional(number, 1)
    period               = optional(number, 30)
    storage_type         = optional(string, "hot")
    describes            = optional(string, "")
    hot_period           = optional(number, null)
  }))
  description = "Map of CLS topics"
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
