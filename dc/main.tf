locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/dc"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_dc_gateway" "this" {
  name                = var.name
  network_type        = var.network_type
  network_instance_id = var.network_instance_id
  gateway_type        = var.gateway_type
  cnn_route_type      = var.cnn_route_type
  tags                = local.default_tags
}
