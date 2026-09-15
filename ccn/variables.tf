variable "name" {
  type        = string
  description = "CCN name"
}

variable "description" {
  type        = string
  description = "CCN description"
  default     = "Managed by Terraform"
}

variable "qos" {
  type        = string
  description = "PT / AU / AG"
  default     = "AG"
}

variable "charge_type" {
  type        = string
  description = "PREPAID or POSTPAID"
  default     = "POSTPAID"
}

variable "bandwidth_limit_type" {
  type        = string
  description = "INTER_REGION_LIMIT or OUTER_REGION_LIMIT"
  default     = "INTER_REGION_LIMIT"
}

variable "route_ecmp_flag" {
  type        = bool
  description = "Enable ECMP routes"
  default     = false
}

variable "attachments" {
  type = map(object({
    instance_id     = string
    instance_type   = string
    instance_region = string
    description     = optional(string, null)
    ccn_uin         = optional(string, null)
    route_table_id  = optional(string, null)
  }))
  description = "Map of CCN attachments (VPC / DIRECTCONNECT / BMVPC / VPNGW)"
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
