variable "instance_name" {
  type        = string
  description = "CKafka instance name"
}

variable "zone_id" {
  type        = number
  description = "Primary zone ID (numeric)"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "kafka_version" {
  type        = string
  description = "Kafka version"
  default     = "2.8.1"
}

variable "band_width" {
  type        = number
  description = "Bandwidth (MB/s)"
  default     = 40
}

variable "disk_size" {
  type        = number
  description = "Disk size GB"
  default     = 200
}

variable "disk_type" {
  type        = string
  description = "Disk type"
  default     = "CLOUD_BASIC"
}

variable "partition" {
  type        = number
  description = "Max partitions"
  default     = 400
}

variable "msg_retention_time" {
  type        = number
  description = "Message retention minutes"
  default     = 1440
}

variable "specifications_type" {
  type        = string
  description = "profession or premium"
  default     = "profession"
}

variable "instance_type" {
  type        = number
  description = "Instance type code"
  default     = 1
}

variable "period" {
  type        = number
  description = "Prepaid period months (when applicable)"
  default     = 1
}

variable "renew_flag" {
  type        = number
  description = "Renew flag"
  default     = 0
}

variable "multi_zone_flag" {
  type        = bool
  description = "Enable multi-AZ"
  default     = false
}

variable "zone_ids" {
  type        = list(number)
  description = "Zone IDs when multi_zone_flag is true"
  default     = []
}

variable "config" {
  type = object({
    auto_create_topic_enable   = optional(bool, true)
    default_num_partitions     = optional(number, 3)
    default_replication_factor = optional(number, 3)
  })
  description = "Instance config"
  default = {
    auto_create_topic_enable   = true
    default_num_partitions     = 3
    default_replication_factor = 3
  }
}

variable "topics" {
  type = map(object({
    partition_num        = optional(number, 3)
    replica_num          = optional(number, 2)
    note                 = optional(string, null)
    enable_white_list    = optional(bool, false)
    ip_white_list        = optional(list(string), [])
    clean_up_policy      = optional(string, "delete")
    sync_replica_min_num = optional(number, null)
    retention            = optional(number, null)
  }))
  description = "Map of topics to create"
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
