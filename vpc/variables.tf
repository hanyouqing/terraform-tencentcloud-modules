variable "vpc_name" {
  type        = string
  description = "Name of the VPC"
  default     = "vpc"

  validation {
    condition     = length(var.vpc_name) >= 1 && length(var.vpc_name) <= 60
    error_message = "vpc_name must be 1-60 characters."
  }
}

variable "cidr_block" {
  type        = string
  description = "Primary CIDR block for the VPC"
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.cidr_block))
    error_message = "cidr_block must be a valid IPv4 CIDR."
  }
}

variable "dns_servers" {
  type        = list(string)
  description = "DNS servers for the VPC (0-5 entries)"
  default     = ["183.60.83.19", "183.60.82.98"]
}

variable "is_multicast" {
  type        = bool
  description = "Enable VPC multicast (whitelist restricted; keep false unless required)"
  default     = false
}

variable "assistant_cidrs" {
  type        = set(string)
  description = "Assistant CIDR blocks for the VPC"
  default     = []
}

variable "public_subnets" {
  type = map(object({
    name              = string
    cidr_block        = string
    availability_zone = string
    is_multicast      = optional(bool, false)
  }))
  description = "Map of public subnets (route to EIP / Internet via default route)"
  default     = {}

  validation {
    condition = alltrue([
      for s in values(var.public_subnets) : can(cidrnetmask(s.cidr_block))
    ])
    error_message = "All public_subnets cidr_block values must be valid IPv4 CIDRs."
  }
}

variable "private_subnets" {
  type = map(object({
    name              = string
    cidr_block        = string
    availability_zone = string
    is_multicast      = optional(bool, false)
  }))
  description = "Map of private subnets (optionally route via NAT gateway)"
  default     = {}

  validation {
    condition = alltrue([
      for s in values(var.private_subnets) : can(cidrnetmask(s.cidr_block))
    ])
    error_message = "All private_subnets cidr_block values must be valid IPv4 CIDRs."
  }
}

variable "create_nat_gateway" {
  type        = bool
  description = "Create a NAT gateway and EIPs for private subnet egress"
  default     = false
}

variable "nat_gateway_name" {
  type        = string
  description = "Name of the NAT gateway"
  default     = "nat-gateway"
}

variable "nat_product_version" {
  type        = number
  description = "NAT product version: 1 = traditional, 2 = standard"
  default     = 2

  validation {
    condition     = contains([1, 2], var.nat_product_version)
    error_message = "nat_product_version must be 1 or 2."
  }
}

variable "nat_bandwidth" {
  type        = number
  description = "Traditional NAT max public bandwidth (Mbps). Ignored for standard NAT."
  default     = 100
}

variable "nat_max_concurrent" {
  type        = number
  description = "Traditional NAT max concurrent connections. Ignored for standard NAT."
  default     = 1000000
}

variable "nat_eip_count" {
  type        = number
  description = "Number of EIPs to allocate and bind to the NAT gateway"
  default     = 1

  validation {
    condition     = var.nat_eip_count >= 1 && var.nat_eip_count <= 10
    error_message = "nat_eip_count must be between 1 and 10."
  }
}

variable "nat_subnet_key" {
  type        = string
  description = "Optional private subnet key used as NAT subnet_id. Empty skips subnet binding."
  default     = ""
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
