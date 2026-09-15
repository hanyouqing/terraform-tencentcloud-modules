locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/organization"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )

  member_uins = {
    for k, v in tencentcloud_organization_org_member.this : k => tonumber(v.id)
  }
}

resource "tencentcloud_organization_org_node" "this" {
  for_each = var.nodes

  name = each.value.name
  parent_node_id = (
    each.value.parent_node_id != null ? each.value.parent_node_id : (
      each.value.parent_key != null
      ? tonumber(tencentcloud_organization_org_node.this[each.value.parent_key].id)
      : var.root_node_id
    )
  )
  remark = each.value.remark
  tags   = merge(local.default_tags, each.value.tags)
}

resource "tencentcloud_organization_org_member" "this" {
  for_each = var.members

  name = each.value.name
  node_id = (
    each.value.node_id != null ? each.value.node_id : (
      each.value.node_key != null
      ? tonumber(tencentcloud_organization_org_node.this[each.value.node_key].id)
      : null
    )
  )
  permission_ids       = each.value.permission_ids
  policy_type          = each.value.policy_type
  remark               = each.value.remark
  pay_uin              = each.value.pay_uin
  force_delete_account = each.value.force_delete_account
  is_modify_nick_name  = each.value.is_modify_nick_name
  record_id            = each.value.record_id
  tags                 = merge(local.default_tags, each.value.tags)
}

resource "tencentcloud_invite_organization_member_operation" "this" {
  for_each = var.invited_members

  member_uin = each.value.member_uin
  name       = each.value.name
  node_id = (
    each.value.node_id != null ? each.value.node_id : (
      each.value.node_key != null
      ? tonumber(tencentcloud_organization_org_node.this[each.value.node_key].id)
      : null
    )
  )
  permission_ids = each.value.permission_ids
  policy_type    = each.value.policy_type
  is_allow_quit  = each.value.is_allow_quit
  remark         = each.value.remark
  pay_uin        = each.value.pay_uin

  dynamic "tags" {
    for_each = merge(local.default_tags, each.value.tags)
    content {
      tag_key   = tags.key
      tag_value = tags.value
    }
  }
}

resource "tencentcloud_organization_org_identity" "this" {
  for_each = var.identities

  identity_alias_name = each.value.identity_alias_name
  description         = each.value.description

  dynamic "identity_policy" {
    for_each = each.value.identity_policies
    content {
      policy_type     = identity_policy.value.policy_type
      policy_id       = identity_policy.value.policy_id
      policy_name     = identity_policy.value.policy_name
      policy_document = identity_policy.value.policy_document
    }
  }
}

resource "tencentcloud_organization_org_manage_policy" "this" {
  for_each = var.manage_policies

  name        = each.value.name
  content     = each.value.content
  type        = each.value.type
  description = each.value.description
}

resource "tencentcloud_organization_org_manage_policy_target" "this" {
  for_each = var.policy_targets

  policy_id   = tonumber(tencentcloud_organization_org_manage_policy.this[each.value.policy_key].policy_id)
  target_type = each.value.target_type
  target_id = (
    each.value.target_id != null ? each.value.target_id : (
      each.value.node_key != null
      ? tonumber(tencentcloud_organization_org_node.this[each.value.node_key].id)
      : (
        each.value.member_key != null
        ? local.member_uins[each.value.member_key]
        : null
      )
    )
  )
  policy_type = each.value.policy_type
}

resource "tencentcloud_organization_org_member_policy_attachment" "this" {
  for_each = var.member_identity_attachments

  policy_name = each.value.policy_name
  identity_id = tonumber(
    each.value.identity_id != null
    ? each.value.identity_id
    : tencentcloud_organization_org_identity.this[each.value.identity_key].id
  )
  member_uins = distinct(concat(
    each.value.member_uins,
    [for k in each.value.member_keys : local.member_uins[k]]
  ))
  description = each.value.description
}
