locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/ccn"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_ccn" "this" {
  name                 = var.name
  description          = var.description
  qos                  = var.qos
  charge_type          = var.charge_type
  bandwidth_limit_type = var.bandwidth_limit_type
  route_ecmp_flag      = var.route_ecmp_flag
  route_overlap_flag   = true
  tags                 = local.default_tags
}

resource "tencentcloud_ccn_attachment_v2" "this" {
  for_each = var.attachments

  ccn_id          = tencentcloud_ccn.this.id
  instance_id     = each.value.instance_id
  instance_type   = each.value.instance_type
  instance_region = each.value.instance_region
  description     = each.value.description
  ccn_uin         = each.value.ccn_uin
  route_table_id  = each.value.route_table_id
}
