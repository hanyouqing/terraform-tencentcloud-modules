locals {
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
