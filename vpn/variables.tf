variable "vpn_gateway_name" {
  type        = string
  description = "VPN gateway name"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "bandwidth" {
  type        = number
  description = "VPN gateway bandwidth Mbps"
  default     = 10
}

variable "charge_type" {
  type        = string
  description = "POSTPAID_BY_HOUR or PREPAID_BY_MONTH"
  default     = "POSTPAID_BY_HOUR"
}

variable "zone" {
  type        = string
  description = "Availability zone for VPN gateway"
  default     = null
}

variable "customer_gateways" {
  type = map(object({
    name              = string
    public_ip_address = string
  }))
  description = "Customer (on-prem) gateways"
  default     = {}
}

variable "vpn_connections" {
  type = map(object({
    name                       = string
    customer_gateway_key       = string
    pre_share_key              = string
    ike_proto_encry_algorithm  = optional(string, "3DES-CBC")
    ike_proto_authen_algorithm = optional(string, "MD5")
    ike_local_identity         = optional(string, "ADDRESS")
    ike_remote_identity        = optional(string, "ADDRESS")
    ike_local_address          = optional(string, null)
    ike_remote_address         = optional(string, null)
    ike_dh_group_name          = optional(string, "GROUP1")
    ike_sa_lifetime_seconds    = optional(number, 86400)
    ipsec_encrypt_algorithm    = optional(string, "3DES-CBC")
    ipsec_integrity_algorithm  = optional(string, "MD5")
    ipsec_sa_lifetime_seconds  = optional(number, 3600)
    ipsec_pfs_dh_group         = optional(string, "DH-GROUP1")
    security_group_policy = list(object({
      local_cidr_block  = string
      remote_cidr_block = list(string)
    }))
  }))
  description = "Site-to-site VPN connections. Treat pre_share_key as secret; do not commit real values."
  default     = {}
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
