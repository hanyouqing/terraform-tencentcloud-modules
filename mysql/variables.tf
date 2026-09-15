variable "instance_name" {
  type        = string
  description = "MySQL instance name"
}

variable "availability_zone" {
  type        = string
  description = "Primary availability zone"
}

variable "first_slave_zone" {
  type        = string
  description = "First slave AZ for multi-AZ (slave_deploy_mode = 1)"
  default     = null
}

variable "engine_version" {
  type        = string
  description = "MySQL engine version"
  default     = "8.0"
}

variable "mem_size" {
  type        = number
  description = "Memory size in MB"
  default     = 4000
}

variable "volume_size" {
  type        = number
  description = "Disk size in GB"
  default     = 200
}

variable "cpu" {
  type        = number
  description = "CPU cores (optional)"
  default     = null
}

variable "charge_type" {
  type        = string
  description = "POSTPAID or PREPAID"
  default     = "POSTPAID"
}

variable "root_password" {
  type        = string
  description = "Root password"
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

variable "intranet_port" {
  type        = number
  description = "Intranet port"
  default     = 3306
}

variable "internet_service" {
  type        = number
  description = "Enable public network: 0 = No, 1 = Yes (prefer 0)"
  default     = 0
}

variable "slave_deploy_mode" {
  type        = number
  description = "0 = single AZ, 1 = multi AZ"
  default     = 1
}

variable "slave_sync_mode" {
  type        = number
  description = "0 = async, 1 = semi-sync, 2 = strong sync"
  default     = 1
}

variable "device_type" {
  type        = string
  description = "UNIVERSAL, EXCLUSIVE, BASIC_V2, CLOUD_NATIVE_CLUSTER, ..."
  default     = "UNIVERSAL"
}

variable "destroy_protect" {
  type        = string
  description = "on or off"
  default     = "on"
}

variable "parameters" {
  type        = map(string)
  description = "MySQL parameters"
  default = {
    character_set_server = "utf8mb4"
    max_connections      = "1000"
  }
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
