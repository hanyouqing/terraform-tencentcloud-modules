variable "instance_name" {
  type        = string
  description = "ES instance name"
}

variable "availability_zone" {
  type        = string
  description = "Availability zone"
}

variable "elasticsearch_version" {
  type        = string
  description = "Elasticsearch version"
  default     = "7.10.1"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "password" {
  type        = string
  description = "ES password"
  sensitive   = true
}

variable "license_type" {
  type        = string
  description = "oss / basic / platinum"
  default     = "basic"
}

variable "basic_security_type" {
  type        = number
  description = "1 disable / 2 enable X-Pack auth (basic license)"
  default     = 2
}

variable "node_info_list" {
  type = list(object({
    node_num  = number
    node_type = string
    type      = optional(string, "hotData")
    disk_size = optional(number)
    disk_type = optional(string)
    encrypt   = optional(bool, false)
  }))
  description = "ES node groups"
  default = [{
    node_num  = 2
    node_type = "ES.S1.MEDIUM8"
    type      = "hotData"
    encrypt   = false
  }]
}

variable "web_node" {
  type = object({
    node_num  = number
    node_type = string
  })
  description = "Optional Kibana/web node"
  default     = null
}

variable "acl_white_list" {
  type        = list(string)
  description = "ES ACL white list"
  default     = []
}

variable "cos_backup" {
  type = object({
    is_auto_backup = bool
    backup_time    = string
  })
  description = "Optional COS auto backup"
  default     = null
}

variable "charge_type" {
  type        = string
  description = "POSTPAID_BY_HOUR or PREPAID"
  default     = "POSTPAID_BY_HOUR"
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
