variable "name" {
  type        = string
  description = "CFS file system name"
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

variable "protocol" {
  type        = string
  description = "NFS or CIFS"
  default     = "NFS"
}

variable "storage_type" {
  type        = string
  description = "SD or HP or TB"
  default     = "SD"
}

variable "access_group_name" {
  type        = string
  description = "Permission group name"
  default     = "default-cfs-pgroup"
}

variable "access_rules" {
  type = list(object({
    auth_client_ip  = string
    priority        = optional(number, 1)
    rw_permission   = optional(string, "rw")
    user_permission = optional(string, "no_root_squash")
  }))
  description = "CFS permission group rules (prefer private CIDRs)"
  default     = []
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
