locals {
  # CIC resources do not support tags; project/environment/tags kept for Terragrunt input parity.
  preset_policy_pairs = {
    for item in flatten([
      for rc_key, rc in var.role_configurations : [
        for policy_id in rc.policy_ids : {
          key                    = "${rc_key}/${policy_id}"
          role_configuration_key = rc_key
          role_policy_id         = policy_id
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

  zone_id        = var.zone_id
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
