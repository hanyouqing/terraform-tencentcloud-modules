locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/lighthouse"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_lighthouse_firewall_template" "this" {
  count = var.create_firewall_template ? 1 : 0

  template_name = var.firewall_template_name
}

resource "tencentcloud_lighthouse_instance" "this" {
  for_each = var.instances

  instance_name = each.value.instance_name
  bundle_id     = each.value.bundle_id
  blueprint_id  = each.value.blueprint_id
  zone          = each.value.zone
  period        = each.value.period
  renew_flag    = each.value.renew_flag
  firewall_template_id = coalesce(
    each.value.firewall_template_id,
    try(tencentcloud_lighthouse_firewall_template.this[0].id, null)
  )
}
