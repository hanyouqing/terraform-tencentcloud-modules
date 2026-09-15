#!/usr/bin/env python3
"""Scaffold identity-center + extend cam for SAML/OIDC/groups."""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

VERSIONS = """terraform {
  required_version = ">= 1.14.2"

  required_providers {
    tencentcloud = {
      source  = "tencentcloudstack/tencentcloud"
      version = "~> 1.83"
    }
  }
}
"""

COMMON_VARS = """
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
"""

EX_HDR = """terraform {
  required_version = ">= 1.14.2"

  required_providers {
    tencentcloud = {
      source  = "tencentcloudstack/tencentcloud"
      version = "~> 1.83"
    }
  }
}

provider "tencentcloud" {
  region = var.region
}

variable "region" {
  type    = string
  default = "ap-guangzhou"
}
"""


def write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content if content.endswith("\n") else content + "\n")
    print(f"wrote {path.relative_to(ROOT)}")


def scaffold_identity_center() -> None:
    mod = ROOT / "identity-center"
    write(
        mod / "versions.tf",
        VERSIONS,
    )
    write(
        mod / "variables.tf",
        '''variable "zone_id" {
  type        = string
  description = "Identity Center zone ID (z-xxxxxxxx)"
}

variable "external_saml_provider" {
  type = object({
    sso_status                = optional(string, "Enabled")
    encoded_metadata_document = optional(string)
    entity_id                 = optional(string)
    login_url                 = optional(string)
    x509_certificate          = optional(string)
  })
  description = "External SAML IdP for Identity Center. Prefer encoded_metadata_document from enterprise IdP."
  default     = null
}

variable "users" {
  type = map(object({
    user_name    = string
    description  = optional(string)
    display_name = optional(string)
    email        = optional(string)
    first_name   = optional(string)
    last_name    = optional(string)
    user_status  = optional(string, "Enabled")
  }))
  description = "Map of CIC users"
  default     = {}
}

variable "groups" {
  type = map(object({
    group_name  = string
    description = optional(string)
    group_type  = optional(string, "Manual")
  }))
  description = "Map of CIC groups"
  default     = {}
}

variable "user_group_attachments" {
  type = map(object({
    user_key  = optional(string)
    user_id   = optional(string)
    group_key = optional(string)
    group_id  = optional(string)
  }))
  description = "Attach users to groups (prefer keys from users/groups maps)"
  default     = {}

  validation {
    condition = alltrue([
      for k, v in var.user_group_attachments :
      (v.user_key != null || v.user_id != null) && (v.group_key != null || v.group_id != null)
    ])
    error_message = "Each user_group_attachment needs user_key|user_id and group_key|group_id."
  }
}

variable "role_configurations" {
  type = map(object({
    role_configuration_name = string
    description             = optional(string)
    relay_state             = optional(string)
    session_duration        = optional(number, 3600)
    policy_ids              = optional(list(number), [])
    custom_policies = optional(map(object({
      document = string
    })), {})
  }))
  description = "Permission sets (role configurations) with preset policy IDs and/or custom policy documents"
  default     = {}
}

variable "role_assignments" {
  type = map(object({
    principal_type          = string
    principal_key           = optional(string)
    principal_id            = optional(string)
    role_configuration_key  = optional(string)
    role_configuration_id   = optional(string)
    target_type             = string
    target_uin              = number
    deprovision_strategy    = optional(string)
  }))
  description = "Assign role configurations to CIC users/groups on org accounts"
  default     = {}

  validation {
    condition = alltrue([
      for k, v in var.role_assignments :
      contains(["User", "Group"], v.principal_type)
      && contains(["ManagerUin", "MemberUin"], v.target_type)
      && (v.principal_key != null || v.principal_id != null)
      && (v.role_configuration_key != null || v.role_configuration_id != null)
    ])
    error_message = "role_assignments require principal User|Group, target ManagerUin|MemberUin, and principal/role refs."
  }
}
'''
        + COMMON_VARS,
    )
    write(
        mod / "main.tf",
        '''locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/identity-center"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )

  preset_policy_pairs = {
    for item in flatten([
      for rc_key, rc in var.role_configurations : [
        for policy_id in rc.policy_ids : {
          key                   = "${rc_key}/${policy_id}"
          role_configuration_key = rc_key
          role_policy_id        = policy_id
        }
      ]
    ]) : item.key => item
  }

  custom_policy_pairs = {
    for item in flatten([
      for rc_key, rc in var.role_configurations : [
        for policy_name, policy in rc.custom_policies : {
          key                    = "${rc_key}/${policy_name}"
          role_configuration_key = rc_key
          role_policy_name       = policy_name
          role_policy_document   = policy.document
        }
      ]
    ]) : item.key => item
  }
}

resource "tencentcloud_identity_center_external_saml_identity_provider" "this" {
  count = var.external_saml_provider != null ? 1 : 0

  zone_id                   = var.zone_id
  sso_status                = var.external_saml_provider.sso_status
  encoded_metadata_document = var.external_saml_provider.encoded_metadata_document
  entity_id                 = var.external_saml_provider.entity_id
  login_url                 = var.external_saml_provider.login_url
  x509_certificate          = var.external_saml_provider.x509_certificate
}

resource "tencentcloud_identity_center_user" "this" {
  for_each = var.users

  zone_id      = var.zone_id
  user_name    = each.value.user_name
  description  = each.value.description
  display_name = each.value.display_name
  email        = each.value.email
  first_name   = each.value.first_name
  last_name    = each.value.last_name
  user_status  = each.value.user_status
}

resource "tencentcloud_identity_center_group" "this" {
  for_each = var.groups

  zone_id     = var.zone_id
  group_name  = each.value.group_name
  description = each.value.description
  group_type  = each.value.group_type
}

resource "tencentcloud_identity_center_user_group_attachment" "this" {
  for_each = var.user_group_attachments

  zone_id = var.zone_id
  user_id = coalesce(
    each.value.user_id,
    try(tencentcloud_identity_center_user.this[each.value.user_key].user_id, null)
  )
  group_id = coalesce(
    each.value.group_id,
    try(tencentcloud_identity_center_group.this[each.value.group_key].group_id, null)
  )
}

resource "tencentcloud_identity_center_role_configuration" "this" {
  for_each = var.role_configurations

  zone_id                 = var.zone_id
  role_configuration_name = each.value.role_configuration_name
  description             = each.value.description
  relay_state             = each.value.relay_state
  session_duration        = each.value.session_duration
}

resource "tencentcloud_identity_center_role_configuration_permission_policy_attachment" "preset" {
  for_each = local.preset_policy_pairs

  zone_id               = var.zone_id
  role_configuration_id = tencentcloud_identity_center_role_configuration.this[each.value.role_configuration_key].role_configuration_id
  role_policy_id        = each.value.role_policy_id
}

resource "tencentcloud_identity_center_role_configuration_permission_custom_policy_attachment" "custom" {
  for_each = local.custom_policy_pairs

  zone_id               = var.zone_id
  role_configuration_id = tencentcloud_identity_center_role_configuration.this[each.value.role_configuration_key].role_configuration_id
  role_policy_name      = each.value.role_policy_name
  role_policy_document  = each.value.role_policy_document
}

resource "tencentcloud_identity_center_role_assignment" "this" {
  for_each = var.role_assignments

  zone_id = var.zone_id
  principal_type = each.value.principal_type
  principal_id = coalesce(
    each.value.principal_id,
    each.value.principal_type == "User"
    ? try(tencentcloud_identity_center_user.this[each.value.principal_key].user_id, null)
    : try(tencentcloud_identity_center_group.this[each.value.principal_key].group_id, null)
  )
  role_configuration_id = coalesce(
    each.value.role_configuration_id,
    try(tencentcloud_identity_center_role_configuration.this[each.value.role_configuration_key].role_configuration_id, null)
  )
  target_type          = each.value.target_type
  target_uin           = each.value.target_uin
  deprovision_strategy = each.value.deprovision_strategy
}
''',
    )
    write(
        mod / "outputs.tf",
        '''output "external_saml_provider_id" {
  description = "External SAML IdP resource ID"
  value       = try(tencentcloud_identity_center_external_saml_identity_provider.this[0].id, null)
}

output "acs_url" {
  description = "ACS URL for configuring enterprise IdP"
  value       = try(tencentcloud_identity_center_external_saml_identity_provider.this[0].acs_url, null)
}

output "user_ids" {
  description = "Map of CIC user IDs"
  value       = { for k, v in tencentcloud_identity_center_user.this : k => v.user_id }
}

output "group_ids" {
  description = "Map of CIC group IDs"
  value       = { for k, v in tencentcloud_identity_center_group.this : k => v.group_id }
}

output "role_configuration_ids" {
  description = "Map of role configuration IDs"
  value = {
    for k, v in tencentcloud_identity_center_role_configuration.this : k => v.role_configuration_id
  }
}

output "role_assignment_ids" {
  description = "Map of role assignment IDs"
  value       = { for k, v in tencentcloud_identity_center_role_assignment.this : k => v.id }
}
''',
    )
    write(
        mod / "README.md",
        """# Identity Center (CIC) Module

Enterprise SSO for Tencent Cloud Organization — SAML IdP, users/groups, permission sets, and account assignments.

## Capabilities

| Capability | Resource |
|------------|----------|
| External SAML IdP | `tencentcloud_identity_center_external_saml_identity_provider` |
| Users / Groups | `tencentcloud_identity_center_user` / `_group` |
| Membership | `tencentcloud_identity_center_user_group_attachment` |
| Permission sets | `tencentcloud_identity_center_role_configuration` + policy attachments |
| Account access | `tencentcloud_identity_center_role_assignment` |

Requires Organization + Identity Center zone (`zone_id`). For single-account CAM SAML/OIDC, use [`../cam`](../cam).

## Examples

- [`examples/basic`](./examples/basic) — SAML IdP + Admin permission set
- [`examples/complete`](./examples/complete) — users/groups + assignments
""",
    )

    # basic example
    write(
        mod / "examples/basic/versions.tf",
        EX_HDR.split("provider")[0],
    )
    write(
        mod / "examples/basic/main.tf",
        EX_HDR
        + '''
variable "zone_id" {
  type        = string
  description = "Identity Center zone ID"
}

variable "saml_metadata_base64" {
  type        = string
  description = "Base64-encoded IdP metadata XML"
  sensitive   = true
}

module "identity_center" {
  source = "../.."

  zone_id = var.zone_id

  external_saml_provider = {
    sso_status                = "Enabled"
    encoded_metadata_document = var.saml_metadata_base64
  }

  role_configurations = {
    admin = {
      role_configuration_name = "OrgAdministrator"
      description             = "Full admin via Identity Center"
      session_duration        = 3600
      # QcloudAdministratorAccess — replace with account-specific policy id if needed
      policy_ids = [1]
    }
  }

  project     = "examples"
  environment = "basic"
}

output "acs_url" {
  value = module.identity_center.acs_url
}

output "role_configuration_ids" {
  value = module.identity_center.role_configuration_ids
}
''',
    )
    write(mod / "examples/basic/README.md", "# Identity Center basic — SAML IdP + Admin permission set\n")

    # complete example
    write(
        mod / "examples/complete/main.tf",
        EX_HDR
        + '''
variable "zone_id" {
  type = string
}

variable "saml_metadata_base64" {
  type      = string
  sensitive = true
}

variable "member_uin" {
  type        = number
  description = "Target member account UIN for role assignment"
}

module "identity_center" {
  source = "../.."

  zone_id = var.zone_id

  external_saml_provider = {
    sso_status                = "Enabled"
    encoded_metadata_document = var.saml_metadata_base64
  }

  users = {
    alice = {
      user_name    = "alice"
      display_name = "Alice Admin"
      email        = "alice@example.com"
      user_status  = "Enabled"
    }
  }

  groups = {
    platform-admins = {
      group_name  = "platform-admins"
      description = "Platform administrators"
    }
  }

  user_group_attachments = {
    alice-admins = {
      user_key  = "alice"
      group_key = "platform-admins"
    }
  }

  role_configurations = {
    readonly = {
      role_configuration_name = "OrgReadOnly"
      description             = "Read-only across member accounts"
      session_duration        = 7200
      policy_ids              = [2]
      custom_policies = {
        deny-iam-write = {
          document = jsonencode({
            version = "2.0"
            statement = [{
              effect   = "deny"
              action   = ["cam:CreateUser", "cam:DeleteUser", "cam:AttachUserPolicy"]
              resource = ["*"]
            }]
          })
        }
      }
    }
  }

  role_assignments = {
    admins-on-member = {
      principal_type         = "Group"
      principal_key          = "platform-admins"
      role_configuration_key = "readonly"
      target_type            = "MemberUin"
      target_uin             = var.member_uin
    }
  }

  project     = "examples"
  environment = "complete"
}

output "acs_url" {
  value = module.identity_center.acs_url
}

output "user_ids" {
  value = module.identity_center.user_ids
}

output "group_ids" {
  value = module.identity_center.group_ids
}

output "role_assignment_ids" {
  value = module.identity_center.role_assignment_ids
}
''',
    )
    write(mod / "examples/complete/README.md", "# Identity Center complete — SAML + users/groups + assignments\n")


def rewrite_cam() -> None:
    cam = ROOT / "cam"
    write(
        cam / "variables.tf",
        '''variable "roles" {
  type = map(object({
    description        = optional(string, "Managed by Terraform")
    console_login      = optional(bool, false)
    session_duration   = optional(number, 7200)
    document           = string
    policy_names       = optional(list(string), [])
    custom_policy_keys = optional(list(string), [])
  }))
  description = "Map of CAM roles. document is the trust policy JSON. custom_policy_keys references keys in custom_policies."
  default     = {}
}

variable "users" {
  type = map(object({
    remark              = optional(string, "")
    console_login       = optional(bool, false)
    use_api             = optional(bool, true)
    need_reset_password = optional(bool, true)
    email               = optional(string, null)
    phone_num           = optional(string, null)
    country_code        = optional(string, "86")
    force_delete        = optional(bool, false)
    policy_names        = optional(list(string), [])
  }))
  description = "Map of CAM users (prefer roles / SSO over long-lived users)"
  default     = {}
}

variable "groups" {
  type = map(object({
    remark             = optional(string, "")
    user_keys          = optional(list(string), [])
    user_names         = optional(list(string), [])
    policy_names       = optional(list(string), [])
    custom_policy_keys = optional(list(string), [])
  }))
  description = "Map of CAM groups with membership and policy attachments"
  default     = {}
}

variable "custom_policies" {
  type = map(object({
    description = optional(string, "Managed by Terraform")
    document    = string
  }))
  description = "Map of custom CAM policies"
  default     = {}
}

variable "saml_providers" {
  type = map(object({
    description = optional(string, "Managed by Terraform")
    meta_data   = string
  }))
  description = "Map of CAM SAML identity providers (IdP metadata, usually Base64 XML)"
  default     = {}
}

variable "oidc_sso" {
  type = object({
    authorization_endpoint = string
    client_id              = string
    identity_key           = string
    identity_url           = string
    mapping_filed          = string
    response_mode          = optional(string, "form_post")
    response_type          = optional(string, "id_token")
    scope                  = optional(list(string), ["openid", "email"])
  })
  description = "Account-level CAM user OIDC SSO (singleton). null to skip."
  default     = null
  sensitive   = true
}

variable "role_sso" {
  type = map(object({
    identity_url    = string
    identity_key    = string
    client_ids      = list(string)
    description     = optional(string, "Managed by Terraform")
    auto_rotate_key = optional(number, 0)
  }))
  description = "OIDC federated identity providers for CAM role SSO (AssumeRoleWithWebIdentity)"
  default     = {}
  sensitive   = true
}

variable "user_saml_config" {
  type = object({
    saml_metadata_document = string
    auxiliary_domain       = optional(string)
    metadata_document_file = optional(string)
  })
  description = "Account-level CAM user SAML SSO config (singleton). null to skip."
  default     = null
  sensitive   = true
}
'''
        + COMMON_VARS,
    )
    write(
        cam / "main.tf",
        '''locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/cam"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )

  user_policy_pairs = {
    for item in flatten([
      for user_key, user in var.users : [
        for policy in user.policy_names : {
          key         = "${user_key}/${policy}"
          user_key    = user_key
          policy_name = policy
        }
      ]
    ]) : item.key => item
  }

  group_named_policy_pairs = {
    for item in flatten([
      for group_key, group in var.groups : [
        for policy in group.policy_names : {
          key         = "${group_key}/${policy}"
          group_key   = group_key
          policy_name = policy
        }
      ]
    ]) : item.key => item
  }

  group_custom_policy_pairs = {
    for item in flatten([
      for group_key, group in var.groups : [
        for policy_key in group.custom_policy_keys : {
          key        = "${group_key}/${policy_key}"
          group_key  = group_key
          policy_key = policy_key
        }
      ]
    ]) : item.key => item
  }
}

resource "tencentcloud_cam_policy" "this" {
  for_each = var.custom_policies

  name        = each.key
  document    = each.value.document
  description = each.value.description
}

resource "tencentcloud_cam_role" "this" {
  for_each = var.roles

  name             = each.key
  document         = each.value.document
  description      = each.value.description
  console_login    = each.value.console_login
  session_duration = each.value.session_duration
  tags             = local.default_tags
}

resource "tencentcloud_cam_role_policy_attachment_by_name" "named" {
  for_each = {
    for item in flatten([
      for role_key, role in var.roles : [
        for policy in role.policy_names : {
          key         = "${role_key}/${policy}"
          role_name   = role_key
          policy_name = policy
        }
      ]
    ]) : item.key => item
  }

  role_name   = tencentcloud_cam_role.this[each.value.role_name].name
  policy_name = each.value.policy_name
}

resource "tencentcloud_cam_role_policy_attachment_by_name" "custom" {
  for_each = {
    for item in flatten([
      for role_key, role in var.roles : [
        for policy_key in role.custom_policy_keys : {
          key        = "${role_key}/${policy_key}"
          role_name  = role_key
          policy_key = policy_key
        }
      ]
    ]) : item.key => item
  }

  role_name   = tencentcloud_cam_role.this[each.value.role_name].name
  policy_name = tencentcloud_cam_policy.this[each.value.policy_key].name
}

resource "tencentcloud_cam_user" "this" {
  for_each = var.users

  name                = each.key
  remark              = each.value.remark
  console_login       = each.value.console_login
  use_api             = each.value.use_api
  need_reset_password = each.value.need_reset_password
  email               = each.value.email
  phone_num           = each.value.phone_num
  country_code        = each.value.country_code
  force_delete        = each.value.force_delete
  tags                = local.default_tags
}

data "tencentcloud_cam_policies" "user_preset" {
  for_each = local.user_policy_pairs

  name = each.value.policy_name
}

resource "tencentcloud_cam_user_policy_attachment" "this" {
  for_each = local.user_policy_pairs

  user_name = tencentcloud_cam_user.this[each.value.user_key].name
  policy_id = data.tencentcloud_cam_policies.user_preset[each.key].policy_list[0].policy_id
}

resource "tencentcloud_cam_group" "this" {
  for_each = var.groups

  name   = each.key
  remark = each.value.remark
}

resource "tencentcloud_cam_group_membership" "this" {
  for_each = {
    for k, g in var.groups : k => g
    if length(concat(g.user_keys, g.user_names)) > 0
  }

  group_id = tencentcloud_cam_group.this[each.key].id
  user_names = distinct(concat(
    each.value.user_names,
    [for uk in each.value.user_keys : tencentcloud_cam_user.this[uk].name]
  ))
}

data "tencentcloud_cam_policies" "group_preset" {
  for_each = local.group_named_policy_pairs

  name = each.value.policy_name
}

resource "tencentcloud_cam_group_policy_attachment" "named" {
  for_each = local.group_named_policy_pairs

  group_id  = tencentcloud_cam_group.this[each.value.group_key].id
  policy_id = data.tencentcloud_cam_policies.group_preset[each.key].policy_list[0].policy_id
}

resource "tencentcloud_cam_group_policy_attachment" "custom" {
  for_each = local.group_custom_policy_pairs

  group_id  = tencentcloud_cam_group.this[each.value.group_key].id
  policy_id = tencentcloud_cam_policy.this[each.value.policy_key].id
}

resource "tencentcloud_cam_saml_provider" "this" {
  for_each = var.saml_providers

  name        = each.key
  meta_data   = each.value.meta_data
  description = each.value.description
}

resource "tencentcloud_cam_oidc_sso" "this" {
  count = var.oidc_sso != null ? 1 : 0

  authorization_endpoint = var.oidc_sso.authorization_endpoint
  client_id              = var.oidc_sso.client_id
  identity_key           = var.oidc_sso.identity_key
  identity_url           = var.oidc_sso.identity_url
  mapping_filed          = var.oidc_sso.mapping_filed
  response_mode          = var.oidc_sso.response_mode
  response_type          = var.oidc_sso.response_type
  scope                  = var.oidc_sso.scope
}

resource "tencentcloud_cam_role_sso" "this" {
  for_each = var.role_sso

  name            = each.key
  identity_url    = each.value.identity_url
  identity_key    = each.value.identity_key
  client_ids      = each.value.client_ids
  description     = each.value.description
  auto_rotate_key = each.value.auto_rotate_key
}

resource "tencentcloud_cam_user_saml_config" "this" {
  count = var.user_saml_config != null ? 1 : 0

  saml_metadata_document = var.user_saml_config.saml_metadata_document
  auxiliary_domain       = var.user_saml_config.auxiliary_domain
  metadata_document_file = var.user_saml_config.metadata_document_file
}
''',
    )
    write(
        cam / "outputs.tf",
        '''output "role_ids" {
  description = "Map of CAM role IDs"
  value       = { for k, v in tencentcloud_cam_role.this : k => v.id }
}

output "policy_ids" {
  description = "Map of custom policy IDs"
  value       = { for k, v in tencentcloud_cam_policy.this : k => v.id }
}

output "user_ids" {
  description = "Map of CAM user IDs"
  value       = { for k, v in tencentcloud_cam_user.this : k => v.id }
}

output "group_ids" {
  description = "Map of CAM group IDs"
  value       = { for k, v in tencentcloud_cam_group.this : k => v.id }
}

output "saml_provider_ids" {
  description = "Map of SAML provider IDs"
  value       = { for k, v in tencentcloud_cam_saml_provider.this : k => v.id }
}

output "saml_provider_arns" {
  description = "Map of SAML provider ARNs"
  value       = { for k, v in tencentcloud_cam_saml_provider.this : k => v.provider_arn }
}

output "oidc_sso_id" {
  description = "CAM OIDC SSO resource ID"
  value       = try(tencentcloud_cam_oidc_sso.this[0].id, null)
}

output "role_sso_ids" {
  description = "Map of CAM role SSO (OIDC) IDs"
  value       = { for k, v in tencentcloud_cam_role_sso.this : k => v.id }
}

output "user_saml_config_id" {
  description = "CAM user SAML config ID"
  value       = try(tencentcloud_cam_user_saml_config.this[0].id, null)
}
''',
    )
    write(
        cam / "README.md",
        """# CAM Module (IAM)

Cloud Access Management: users, groups, roles, policies, plus **SAML / OIDC SSO**.

## Capabilities

| Capability | Input | Resource |
|------------|-------|----------|
| Custom policies | `custom_policies` | `tencentcloud_cam_policy` |
| Roles + attachments | `roles` | `tencentcloud_cam_role` |
| Users + attachments | `users` | `tencentcloud_cam_user` |
| Groups + membership | `groups` | `tencentcloud_cam_group` / `_membership` |
| SAML IdP (role federation) | `saml_providers` | `tencentcloud_cam_saml_provider` |
| User SAML SSO | `user_saml_config` | `tencentcloud_cam_user_saml_config` |
| User OIDC SSO | `oidc_sso` | `tencentcloud_cam_oidc_sso` |
| Role OIDC SSO | `role_sso` | `tencentcloud_cam_role_sso` |

For **Organization multi-account SSO** (Identity Center / CIC), use [`../identity-center`](../identity-center).

## SAML role trust example

```hcl
saml_providers = {
  okta = {
    description = "Okta IdP"
    meta_data   = var.okta_metadata_base64
  }
}

roles = {
  okta-admin = {
    description = "SAML federated admin"
    document = jsonencode({
      version = "2.0"
      statement = [{
        effect = "allow"
        action = ["name/sts:AssumeRoleWithSAML"]
        principal = {
          qcs = ["qcs::cam::uin/${var.account_uin}:saml-provider/okta"]
        }
      }]
    })
    policy_names = ["QcloudAdministratorAccess"]
  }
}
```
""",
    )

    write(
        cam / "examples/complete/main.tf",
        '''module "cam" {
  source = "../.."

  custom_policies = {
    app-cos-limited = {
      description = "Limited COS access for app"
      document = jsonencode({
        version = "2.0"
        statement = [{
          effect   = "allow"
          action   = ["cos:GetObject", "cos:PutObject"]
          resource = ["qcs::cos:*:*:tf-example-*"]
        }]
      })
    }
  }

  roles = {
    app-runtime = {
      description = "Application runtime role"
      document = jsonencode({
        version = "2.0"
        statement = [{
          effect    = "allow"
          principal = { service = ["cvm.qcloud.com"] }
          action    = ["name/sts:AssumeRole"]
        }]
      })
      custom_policy_keys = ["app-cos-limited"]
    }
  }

  groups = {
    developers = {
      remark       = "Application developers"
      policy_names = ["QcloudCOSReadonlyAccess"]
    }
  }

  # Wire real IdP metadata via TF_VAR_saml_metadata_base64 when applying
  saml_providers = length(var.saml_metadata_base64) > 0 ? {
    enterprise-idp = {
      description = "Enterprise SAML IdP"
      meta_data   = var.saml_metadata_base64
    }
  } : {}

  project     = "examples"
  environment = "complete"
}

variable "saml_metadata_base64" {
  type        = string
  description = "Optional Base64 IdP metadata; empty skips SAML provider"
  default     = ""
  sensitive   = true
}
''',
    )


def main() -> None:
    rewrite_cam()
    scaffold_identity_center()


if __name__ == "__main__":
    main()
