locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/waf"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_waf_saas_domain" "this" {
  for_each = var.saas_domains

  instance_id     = each.value.instance_id
  domain          = each.value.domain
  upstream_type   = each.value.upstream_type
  src_list        = length(each.value.src_list) > 0 ? each.value.src_list : null
  upstream_domain = each.value.upstream_domain
  load_balance    = each.value.load_balance
  weights         = length(each.value.weights) > 0 ? each.value.weights : null
  is_cdn          = each.value.is_cdn
  https_rewrite   = each.value.https_rewrite
  status          = each.value.status

  dynamic "ports" {
    for_each = each.value.ports
    content {
      port              = ports.value.port
      protocol          = ports.value.protocol
      upstream_port     = ports.value.upstream_port
      upstream_protocol = ports.value.upstream_protocol
    }
  }
}
