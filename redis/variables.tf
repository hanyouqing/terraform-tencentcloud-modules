variable "name" {
  type        = string
  description = "Redis instance name"
}

variable "availability_zone" {
  type        = string
  description = "Availability zone"
}

variable "type_id" {
  type        = number
  description = "Redis type ID (e.g. 15 = Redis 6.2 standard, 16 = cluster)"
  default     = 15
}

variable "mem_size" {
  type        = number
  description = "Memory size in MB"
  default     = 1024
}

variable "password" {
  type        = string
  description = "Redis password (8-16 chars)"
  sensitive   = true
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "security_groups" {
  type        = list(string)
  description = "Security group IDs"
  default     = []
}

variable "port" {
  type        = number
  description = "Redis port"
  default     = 6379
}

variable "charge_type" {
  type        = string
  description = "POSTPAID or PREPAID"
  default     = "POSTPAID"
}

variable "redis_shard_num" {
  type        = number
  description = "Shard count (cluster editions)"
  default     = 1
}

variable "redis_replicas_num" {
  type        = number
  description = "Replica count"
  default     = 1
}

variable "replica_zone_ids" {
  type        = list(number)
  description = "Replica zone IDs for multi-AZ"
  default     = []
}

variable "replicas_read_only" {
  type        = bool
  description = "Enable replica read-only"
  default     = false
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
