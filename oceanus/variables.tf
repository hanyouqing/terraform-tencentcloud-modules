
variable "work_space_id" {
  type        = string
  description = "Oceanus workspace SerialId"
}

variable "folders" {
  type = map(object({
    folder_name = string
    parent_id   = optional(string, "root")
    folder_type = optional(number, 0)
  }))
  description = "Map of Oceanus folders"
  default     = {}
}

variable "jobs" {
  type = map(object({
    name          = string
    job_type      = number
    cluster_type  = number
    cluster_id    = optional(string)
    cu_mem        = optional(number, 4)
    remark        = optional(string)
    folder_key    = optional(string)
    folder_id     = optional(string)
    flink_version = optional(string, "Flink-1.16")
  }))
  description = "Map of Oceanus jobs (1=SQL, 2=JAR; cluster_type 1=shared 2=exclusive)"
  default     = {}
}

variable "resources" {
  type = map(object({
    name                   = string
    resource_type          = optional(number, 1)
    remark                 = optional(string)
    resource_config_remark = optional(string)
    folder_key             = optional(string)
    folder_id              = optional(string)
    bucket                 = string
    path                   = string
    region                 = optional(string)
  }))
  description = "Map of Oceanus JAR/resources stored in COS"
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
