locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/kms"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_kms_key" "this" {
  for_each = var.keys

  alias                         = each.value.alias
  description                   = each.value.description
  key_usage                     = each.value.key_usage
  is_enabled                    = each.value.is_enabled
  pending_delete_window_in_days = each.value.pending_delete_window_in_days
  key_rotation_enabled          = each.value.rotation_enabled
  tags                          = merge(local.default_tags, each.value.tags)
}

resource "tencentcloud_ssm_secret" "this" {
  for_each = var.secrets

  secret_name             = each.value.secret_name
  description             = each.value.description
  secret_type             = each.value.secret_type
  kms_key_id              = each.value.kms_key_id != null ? each.value.kms_key_id : try(tencentcloud_kms_key.this[each.key].id, null)
  recovery_window_in_days = each.value.recovery_window_in_days
  is_enabled              = each.value.is_enabled
  tags                    = local.default_tags
}

resource "tencentcloud_ssm_secret_version" "this" {
  for_each = {
    for k, v in var.secrets : k => v
    if v.secret_string != null
  }

  secret_name   = tencentcloud_ssm_secret.this[each.key].secret_name
  version_id    = "v1"
  secret_string = each.value.secret_string
}
