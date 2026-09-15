
variable "instance_name" {
  type        = string
  description = "ClickHouse instance name"
}

variable "zone" {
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

variable "product_version" {
  type        = string
  description = "ClickHouse product version"
  default     = "21.8.12.29"
}

variable "charge_type" {
  type        = string
  description = "POSTPAID_BY_HOUR or PREPAID"
  default     = "POSTPAID_BY_HOUR"
}

variable "ha_flag" {
  type        = bool
  description = "High availability"
  default     = true
}

variable "ck_default_user_pwd" {
  type        = string
  description = "Default user password"
  sensitive   = true
  default     = null
}

variable "data_spec" {
  type = object({
    spec_name = string
    count     = number
    disk_size = number
  })
  description = "Data node specification"
  default = {
    spec_name = "SCH6"
    count     = 2
    disk_size = 300
  }
}

variable "common_spec" {
  type = object({
    spec_name = string
    count     = number
    disk_size = number
  })
  description = "ZK / common node specification (count must be 3 when set). Null to omit."
  default     = null
  nullable    = true
}

variable "renew_flag" {
  type        = number
  description = "PREPAID renew flag"
  default     = null
}

variable "time_span" {
  type        = number
  description = "PREPAID time span (months)"
  default     = null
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
