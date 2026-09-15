locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/cdn"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_cdn_domain" "this" {
  for_each = var.domains

  domain              = each.value.domain
  service_type        = each.value.service_type
  area                = each.value.area
  range_origin_switch = each.value.range_origin_switch

  origin {
    origin_type          = each.value.origin_type
    origin_list          = each.value.origin_list
    origin_pull_protocol = each.value.origin_pull_protocol
  }

  https_config {
    https_switch         = each.value.https_switch
    http2_switch         = each.value.http2_switch
    ocsp_stapling_switch = "off"
    spdy_switch          = "off"
    verify_client        = "off"

    force_redirect {
      switch               = each.value.force_redirect_switch
      redirect_type        = each.value.force_redirect_type
      redirect_status_code = 301
    }
  }

  tags = local.default_tags
}
