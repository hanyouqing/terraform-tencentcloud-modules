variable "instance_name" {
  type        = string
  description = "Base name for CVM instances"
}

variable "instance_count" {
  type        = number
  description = "Number of instances to create"
  default     = 1

  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 100
    error_message = "instance_count must be between 1 and 100."
  }
}

variable "availability_zone" {
  type        = string
  description = "Availability zone"
}

variable "image_id" {
  type        = string
  description = "Image ID. If null, resolved from image_os_name filters."
  default     = null
}

variable "image_os_name" {
  type        = string
  description = "OS name filter used when image_id is null"
  default     = "Ubuntu Server 22.04 LTS"
}

variable "instance_type" {
  type        = string
  description = "CVM instance type (e.g. S5.MEDIUM4)"
  default     = "S5.MEDIUM4"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "security_group_ids" {
  type        = list(string)
  description = "Security group IDs"
  default     = []
}

variable "allocate_public_ip" {
  type        = bool
  description = "Allocate public IP (prefer false for private workloads)"
  default     = false
}

variable "internet_max_bandwidth_out" {
  type        = number
  description = "Public outbound bandwidth Mbps when allocate_public_ip is true"
  default     = 10
}

variable "system_disk_type" {
  type        = string
  description = "System disk type"
  default     = "CLOUD_PREMIUM"

  validation {
    condition     = contains(["LOCAL_BASIC", "LOCAL_SSD", "CLOUD_BASIC", "CLOUD_SSD", "CLOUD_PREMIUM", "CLOUD_BSSD", "CLOUD_HSSD", "CLOUD_TSSD"], var.system_disk_type)
    error_message = "Invalid system_disk_type."
  }
}

variable "system_disk_size" {
  type        = number
  description = "System disk size in GB"
  default     = 50
}

variable "data_disks" {
  type = list(object({
    data_disk_type         = string
    data_disk_size         = number
    encrypt                = optional(bool, true)
    delete_with_instance   = optional(bool, true)
    throughput_performance = optional(number, null)
  }))
  description = "Optional data disks"
  default     = []
}

variable "password" {
  type        = string
  description = "Login password (mutually exclusive with key_ids / key_name in practice)"
  default     = null
  sensitive   = true
}

variable "key_ids" {
  type        = list(string)
  description = "SSH key pair IDs"
  default     = []
}

variable "hostname" {
  type        = string
  description = "Hostname prefix"
  default     = null
}

variable "user_data_raw" {
  type        = string
  description = "User data script (plain text; module base64-encodes)"
  default     = null
}

variable "instance_charge_type" {
  type        = string
  description = "POSTPAID_BY_HOUR or PREPAID"
  default     = "POSTPAID_BY_HOUR"
}

variable "disable_security_service" {
  type        = bool
  description = "Disable YunJing security agent"
  default     = false
}

variable "disable_monitor_service" {
  type        = bool
  description = "Disable cloud monitor agent"
  default     = false
}

variable "cam_role_name" {
  type        = string
  description = "CAM role name attached to the instance"
  default     = null
}

variable "placement_group_id" {
  type        = string
  description = "Placement group ID"
  default     = null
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
