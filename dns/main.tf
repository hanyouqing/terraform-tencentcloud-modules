locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/dns"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_dnspod_record" "this" {
  for_each = var.dnspod_records

  domain      = each.value.domain
  sub_domain  = each.value.sub_domain
  record_type = each.value.record_type
  record_line = each.value.record_line
  value       = each.value.value
  ttl         = each.value.ttl
  mx          = each.value.mx
  status      = each.value.status
  remark      = each.value.remark
  weight      = each.value.weight
}

resource "tencentcloud_private_dns_zone" "this" {
  for_each = var.private_zones

  domain               = each.value.domain
  remark               = each.value.remark
  dns_forward_status   = each.value.dns_forward_status
  cname_speedup_status = each.value.cname_speedup_status
  tags                 = local.default_tags

  dynamic "vpc_set" {
    for_each = each.value.vpc_bindings
    content {
      region      = vpc_set.value.region
      uniq_vpc_id = vpc_set.value.uniq_vpc_id
    }
  }
}

resource "tencentcloud_private_dns_record" "this" {
  for_each = var.private_records

  zone_id      = tencentcloud_private_dns_zone.this[each.value.zone_key].id
  sub_domain   = each.value.sub_domain
  record_type  = each.value.record_type
  record_value = each.value.record_value
  ttl          = each.value.ttl
  weight       = each.value.weight
  mx           = each.value.mx
  status       = each.value.status
}
