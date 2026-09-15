variable "deploy_region" {
  type        = string
  description = "Deploy region"
}

variable "deploy_zone" {
  type        = string
  description = "Deploy availability zone"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "vpc_cidr_block" {
  type        = string
  description = "VPC CIDR that requires service activation"
}

variable "cidr_block" {
  type        = string
  description = "Subnet CIDR that requires service activation"
}

variable "resource_edition" {
  type        = string
  description = "standard or pro"
  default     = "standard"

  validation {
    condition     = contains(["standard", "pro"], var.resource_edition)
    error_message = "resource_edition must be standard or pro."
  }
}

variable "resource_node" {
  type        = number
  description = "Number of resource nodes"
  default     = 50
}

variable "time_span" {
  type        = number
  description = "Billing duration (months)"
  default     = 1
}

variable "time_unit" {
  type        = string
  description = "Billing unit (only m supported)"
  default     = "m"
}

variable "auto_renew_flag" {
  type        = number
  description = "1 = auto renew, 0 = not"
  default     = 1
}

variable "package_bandwidth" {
  type        = number
  description = "Bandwidth expansion packets (integer multiple of 4)"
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
