locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/mysql"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_mysql_instance" "this" {
  instance_name     = var.instance_name
  availability_zone = var.availability_zone
  first_slave_zone  = var.slave_deploy_mode == 1 ? var.first_slave_zone : null
  engine_version    = var.engine_version
  mem_size          = var.mem_size
  volume_size       = var.volume_size
  cpu               = var.cpu
  charge_type       = var.charge_type
  root_password     = var.root_password
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_groups   = length(var.security_groups) > 0 ? var.security_groups : null
  intranet_port     = var.intranet_port
  internet_service  = var.internet_service
  slave_deploy_mode = var.slave_deploy_mode
  slave_sync_mode   = var.slave_sync_mode
  device_type       = var.device_type
  destroy_protect   = var.destroy_protect
  parameters        = var.parameters
  tags              = local.default_tags

  timeouts {
    create = "30m"
    delete = "30m"
  }

  lifecycle {
    precondition {
      condition     = var.slave_deploy_mode != 1 || var.first_slave_zone != null
      error_message = "first_slave_zone is required when slave_deploy_mode is 1."
    }
  }
}
