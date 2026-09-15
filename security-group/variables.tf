variable "name" {
  type        = string
  description = "Name of the security group"
}

variable "description" {
  type        = string
  description = "Description of the security group"
  default     = "Managed by Terraform"
}

variable "project_id" {
  type        = number
  description = "Project ID"
  default     = 0
}

variable "ingress_rules" {
  type = list(object({
    action             = string
    protocol           = optional(string, "TCP")
    port               = optional(string, "ALL")
    cidr_block         = optional(string, null)
    ipv6_cidr_block    = optional(string, null)
    source_security_id = optional(string, null)
    description        = optional(string, "")
  }))
  description = "Ordered ingress rules. Default empty (locked down)."
  default     = []

  validation {
    condition = alltrue([
      for r in var.ingress_rules : contains(["ACCEPT", "DROP"], r.action)
    ])
    error_message = "ingress_rules.action must be ACCEPT or DROP."
  }
}

variable "egress_rules" {
  type = list(object({
    action             = string
    protocol           = optional(string, "ALL")
    port               = optional(string, "ALL")
    cidr_block         = optional(string, null)
    ipv6_cidr_block    = optional(string, null)
    source_security_id = optional(string, null)
    description        = optional(string, "")
  }))
  description = "Ordered egress rules. Default allows all outbound."
  default = [
    {
      action      = "ACCEPT"
      protocol    = "ALL"
      port        = "ALL"
      cidr_block  = "0.0.0.0/0"
      description = "Allow all outbound"
    }
  ]
}

variable "manage_rules" {
  type        = bool
  description = "Whether to manage rules via tencentcloud_security_group_rule_set"
  default     = true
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
