variable "name" {
  type        = string
  description = "PostgreSQL instance name"
}

variable "availability_zone" {
  type        = string
  description = "Availability zone"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "root_user" {
  type        = string
  description = "Root username"
  default     = "root123"
}

variable "root_password" {
  type        = string
  description = "Root password"
  sensitive   = true
}

variable "db_major_version" {
  type        = string
  description = "Major version: 10-16"
  default     = "15"
}

variable "engine_version" {
  type        = string
  description = "Engine version e.g. 15.1"
  default     = "15.1"
}

variable "charset" {
  type        = string
  description = "Character set"
  default     = "UTF8"
}

variable "cpu" {
  type        = number
  description = "CPU cores"
  default     = 2
}

variable "memory" {
  type        = number
  description = "Memory in GB"
  default     = 4
}

variable "storage" {
  type        = number
  description = "Storage in GB"
  default     = 100
}

variable "charge_type" {
  type        = string
  description = "POSTPAID_BY_HOUR or PREPAID"
  default     = "POSTPAID_BY_HOUR"
}

variable "security_groups" {
  type        = list(string)
  description = "Security group IDs"
  default     = []
}

variable "project_id" {
  type        = number
  description = "Tencent Cloud project ID"
  default     = 0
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
