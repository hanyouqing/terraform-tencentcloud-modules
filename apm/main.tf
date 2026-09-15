locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/apm"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}


resource "tencentcloud_apm_instance" "this" {
  name                = var.name
  description         = var.description
  trace_duration      = var.trace_duration
  span_daily_counters = var.span_daily_counters
  pay_mode            = var.pay_mode
  tags                = local.default_tags
}
