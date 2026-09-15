locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/tcr"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_tcr_instance" "this" {
  name                  = var.name
  instance_type         = var.instance_type
  open_public_operation = var.open_public_operation
  tags                  = local.default_tags

  dynamic "security_policy" {
    for_each = var.open_public_operation ? var.security_policies : []
    content {
      cidr_block  = security_policy.value.cidr_block
      description = security_policy.value.description
    }
  }
}

resource "tencentcloud_tcr_namespace" "this" {
  for_each = var.namespaces

  instance_id    = tencentcloud_tcr_instance.this.id
  name           = each.key
  is_public      = each.value.is_public
  is_auto_scan   = each.value.is_auto_scan
  is_prevent_vul = each.value.is_prevent_vul
  severity       = each.value.severity
}

resource "tencentcloud_tcr_repository" "this" {
  for_each = var.repositories

  instance_id    = tencentcloud_tcr_instance.this.id
  namespace_name = tencentcloud_tcr_namespace.this[each.value.namespace_key].name
  name           = each.key
  brief_desc     = each.value.brief_desc
  description    = each.value.description
}
