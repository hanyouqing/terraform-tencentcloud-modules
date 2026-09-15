variable "root_node_id" {
  type        = number
  description = "Root / parent organization node ID (from console or DescribeOrganizationNodes). Used when a node has neither parent_key nor parent_node_id."
}

variable "nodes" {
  type = map(object({
    name           = string
    parent_key     = optional(string)
    parent_node_id = optional(number)
    remark         = optional(string)
    tags           = optional(map(string), {})
  }))
  description = "Organization units (departments). parent_key references another key in this map; otherwise parent_node_id or root_node_id is used."
  default     = {}
}

variable "members" {
  type = map(object({
    name                 = string
    node_key             = optional(string)
    node_id              = optional(number)
    permission_ids       = list(number)
    policy_type          = optional(string, "Financial")
    remark               = optional(string)
    pay_uin              = optional(string)
    force_delete_account = optional(bool, false)
    is_modify_nick_name  = optional(number)
    record_id            = optional(number)
    tags                 = optional(map(string), {})
  }))
  description = "Create new organization member accounts (CreateOrganizationMember)."
  default     = {}

  validation {
    condition = alltrue([
      for m in values(var.members) :
      contains(m.permission_ids, 1) && contains(m.permission_ids, 2)
    ])
    error_message = "permission_ids must include 1 (view bill) and 2 (check balance)."
  }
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
  description = "Invite existing Tencent Cloud accounts into the organization."
  default     = {}

  validation {
    condition = alltrue([
      for m in values(var.invited_members) :
      contains(["Allow", "Denied", "Disallow"], m.is_allow_quit)
    ])
    error_message = "is_allow_quit must be Allow, Denied, or Disallow."
  }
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
  description = "Organization access identities (cross-account assume roles) for member accounts."
  default     = {}
}

variable "manage_policies" {
  type = map(object({
    name        = string
    content     = string
    type        = optional(string, "SERVICE_CONTROL_POLICY")
    description = optional(string)
  }))
  description = "Organization SCPs / tag policies (org_manage_policy)."
  default     = {}

  validation {
    condition = alltrue([
      for p in values(var.manage_policies) :
      contains(["SERVICE_CONTROL_POLICY", "TAG_POLICY"], p.type)
    ])
    error_message = "manage_policies.type must be SERVICE_CONTROL_POLICY or TAG_POLICY."
  }
}

variable "policy_targets" {
  type = map(object({
    policy_key  = string
    target_type = string
    target_id   = optional(number)
    node_key    = optional(string)
    member_key  = optional(string)
    policy_type = optional(string, "SERVICE_CONTROL_POLICY")
  }))
  description = "Attach manage policies to NODE (OU) or MEMBER. Use node_key/member_key from this module or explicit target_id."
  default     = {}

  validation {
    condition = alltrue([
      for t in values(var.policy_targets) :
      contains(["NODE", "MEMBER"], t.target_type)
    ])
    error_message = "policy_targets.target_type must be NODE or MEMBER."
  }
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
  description = "Grant organization identities to member accounts (up to 10 UINs per attachment)."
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
