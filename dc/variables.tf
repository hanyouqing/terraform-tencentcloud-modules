variable "name" {
  type        = string
  description = "DC Gateway name"
}

variable "network_type" {
  type        = string
  description = "VPC or CCN"
  default     = "VPC"

  validation {
    condition     = contains(["VPC", "CCN"], var.network_type)
    error_message = "network_type must be VPC or CCN."
  }
}

variable "network_instance_id" {
  type        = string
  description = "VPC ID or CCN ID depending on network_type"
}

variable "gateway_type" {
  type        = string
  description = "NORMAL or NAT (CCN only supports NORMAL)"
  default     = "NORMAL"
}

variable "cnn_route_type" {
  type        = string
  description = "BGP or STATIC (CCN DCG)"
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
