locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/emr"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}


resource "tencentcloud_emr_cluster" "this" {
  product_id       = var.product_id
  display_strategy = var.display_strategy
  instance_name    = var.instance_name
  support_ha       = var.support_ha
  softwares        = var.softwares
  pay_mode         = var.pay_mode
  time_span        = var.time_span
  time_unit        = var.time_unit
  sg_id            = var.security_group_id
  tags             = local.default_tags

  vpc_settings = {
    vpc_id    = var.vpc_id
    subnet_id = var.subnet_id
  }

  login_settings = {
    password = var.password
  }

  placement = {
    zone       = var.availability_zone
    project_id = var.project_id
  }

  resource_spec {
    master_count = var.master_count
    core_count   = var.core_count

    master_resource_spec {
      mem_size     = var.node_spec.mem_size
      cpu          = var.node_spec.cpu
      disk_size    = var.node_spec.disk_size
      disk_type    = var.node_spec.disk_type
      spec         = var.node_spec.spec
      storage_type = var.node_spec.storage_type
      root_size    = var.node_spec.root_size
    }

    core_resource_spec {
      mem_size     = var.node_spec.mem_size
      cpu          = var.node_spec.cpu
      disk_size    = var.node_spec.disk_size
      disk_type    = var.node_spec.disk_type
      spec         = var.node_spec.spec
      storage_type = var.node_spec.storage_type
      root_size    = var.node_spec.root_size
    }
  }
}
