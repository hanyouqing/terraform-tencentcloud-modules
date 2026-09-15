
variable "instance_name" {
  type        = string
  description = "EMR cluster name"
}

variable "product_id" {
  type        = number
  description = "EMR product ID (see Tencent docs; e.g. 4 = Hadoop)"
  default     = 4
}

variable "availability_zone" {
  type        = string
  description = "Placement zone"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "security_group_id" {
  type        = string
  description = "Security group ID"
}

variable "password" {
  type        = string
  description = "Cluster login password"
  sensitive   = true
}

variable "softwares" {
  type        = list(string)
  description = "Software components"
  default     = ["zookeeper-3.6.1", "hadoop-3.2.2", "spark-3.2.2"]
}

variable "support_ha" {
  type        = number
  description = "0 = no HA, 1 = HA"
  default     = 0
}

variable "pay_mode" {
  type        = number
  description = "0 = postpaid, 1 = prepaid"
  default     = 0
}

variable "time_span" {
  type        = number
  description = "Billing time span"
  default     = 3600
}

variable "time_unit" {
  type        = string
  description = "Billing time unit"
  default     = "s"
}

variable "project_id" {
  type        = number
  description = "Tencent Cloud project ID"
  default     = 0
}

variable "master_count" {
  type        = number
  description = "Master node count"
  default     = 1
}

variable "core_count" {
  type        = number
  description = "Core node count"
  default     = 2
}

variable "node_spec" {
  type = object({
    mem_size     = optional(number, 8192)
    cpu          = optional(number, 4)
    disk_size    = optional(number, 100)
    disk_type    = optional(string, "CLOUD_PREMIUM")
    spec         = string
    storage_type = optional(number, 5)
    root_size    = optional(number, 50)
  })
  description = "Shared master/core resource spec"
}

variable "display_strategy" {
  type        = string
  description = "Console display strategy"
  default     = "clusterList"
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
