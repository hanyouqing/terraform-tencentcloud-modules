locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/postgresql"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}


resource "tencentcloud_postgresql_instance" "this" {
  name              = var.name
  availability_zone = var.availability_zone
  charge_type       = var.charge_type
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  db_major_version  = var.db_major_version
  engine_version    = var.engine_version
  root_user         = var.root_user
  root_password     = var.root_password
  charset           = var.charset
  project_id        = var.project_id
  cpu               = var.cpu
  memory            = var.memory
  storage           = var.storage
  security_groups   = length(var.security_groups) > 0 ? var.security_groups : null
  tags              = local.default_tags

  timeouts {
    create = "60m"
    update = "60m"
  }
}
