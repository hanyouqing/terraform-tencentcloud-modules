locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/bastion"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_dasb_resource" "this" {
  deploy_region     = var.deploy_region
  deploy_zone       = var.deploy_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  vpc_cidr_block    = var.vpc_cidr_block
  cidr_block        = var.cidr_block
  resource_edition  = var.resource_edition
  resource_node     = var.resource_node
  time_unit         = var.time_unit
  time_span         = var.time_span
  auto_renew_flag   = var.auto_renew_flag
  package_bandwidth = var.package_bandwidth > 0 ? var.package_bandwidth : null
}
