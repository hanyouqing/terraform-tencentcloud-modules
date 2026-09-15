variable "root_node_id" {
  type        = number
  description = "Organization root node ID"
}

variable "nodes" {
  type = map(object({
    name           = string
    parent_key     = optional(string)
    parent_node_id = optional(number)
    remark         = optional(string)
    tags           = optional(map(string), {})
  }))
  description = "OU tree passed to the organization module"
  default = {
    security  = { name = "Security", remark = "Security / audit" }
    shared    = { name = "Shared", remark = "Shared services" }
    workloads = { name = "Workloads", remark = "Application accounts" }
    prod = {
      name       = "Prod"
      parent_key = "workloads"
    }
    nonprod = {
      name       = "NonProd"
      parent_key = "workloads"
    }
  }
}

variable "create_members" {
  type = map(object({
    name                 = string
    node_key             = optional(string)
    node_id              = optional(number)
    permission_ids       = list(number)
    policy_type          = optional(string, "Financial")
    remark               = optional(string)
    pay_uin              = optional(string)
    force_delete_account = optional(bool, false)
    tags                 = optional(map(string), {})
  }))
  description = "Member accounts to create"
  default     = {}
}

variable "invited_members" {
  type = map(object({
    member_uin     = number
    name           = string
    node_key       = optional(string)
    node_id        = optional(number)
    permission_ids = list(number)
    policy_type    = optional(string, "Financial")
    is_allow_quit  = optional(string, "Allow")
    remark         = optional(string)
    pay_uin        = optional(string)
    tags           = optional(map(string), {})
  }))
  description = "Existing accounts to invite"
  default     = {}
}

variable "identities" {
  type = map(object({
    identity_alias_name = string
    description         = optional(string)
    identity_policies = list(object({
      policy_type     = optional(number, 2)
      policy_id       = optional(number)
      policy_name     = optional(string)
      policy_document = optional(string)
    }))
  }))
  description = "Cross-account organization identities"
  default = {
    org-admin = {
      identity_alias_name = "OrganizationAdmin"
      description         = "Admin access into member accounts"
      identity_policies = [{
        policy_type = 2
        policy_id   = 1
        policy_name = "AdministratorAccess"
      }]
    }
  }
}

variable "enable_baseline_scp" {
  type        = bool
  description = "Attach a baseline deny SCP to the Workloads OU (node key 'workloads')"
  default     = true
}

variable "baseline_scp_content" {
  type        = string
  description = "JSON SCP document when enable_baseline_scp is true"
  default     = null
}

variable "workloads_node_key" {
  type        = string
  description = "Node key used as SCP target when enable_baseline_scp is true"
  default     = "workloads"
}

variable "member_identity_attachments" {
  type = map(object({
    policy_name  = string
    identity_key = optional(string)
    identity_id  = optional(number)
    member_keys  = optional(list(string), [])
    member_uins  = optional(list(number), [])
    description  = optional(string)
  }))
  description = "Optional identity grants onto members"
  default     = {}
}

variable "project" {
  type        = string
  description = "Project name for tagging"
  default     = "landing-zone"
}

variable "environment" {
  type        = string
  description = "Environment name for tagging"
  default     = "management"
}

variable "tags" {
  type        = map(string)
  description = "Additional tags"
  default     = {}
}
