locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/clickhouse"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}


resource "tencentcloud_clickhouse_instance" "this" {
  instance_name       = var.instance_name
  zone                = var.zone
  vpc_id              = var.vpc_id
  subnet_id           = var.subnet_id
  product_version     = var.product_version
  charge_type         = var.charge_type
  ha_flag             = var.ha_flag
  ck_default_user_pwd = var.ck_default_user_pwd
  renew_flag          = var.renew_flag
  time_span           = var.time_span

  data_spec {
    spec_name = var.data_spec.spec_name
    count     = var.data_spec.count
    disk_size = var.data_spec.disk_size
  }

  dynamic "common_spec" {
    for_each = var.common_spec != null ? [var.common_spec] : []
    content {
      spec_name = common_spec.value.spec_name
      count     = common_spec.value.count
      disk_size = common_spec.value.disk_size
    }
  }
}
