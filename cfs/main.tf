locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/cfs"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_cfs_access_group" "this" {
  name        = var.access_group_name
  description = "Managed by Terraform"
}

resource "tencentcloud_cfs_access_rule" "this" {
  count = length(var.access_rules)

  access_group_id = tencentcloud_cfs_access_group.this.id
  auth_client_ip  = var.access_rules[count.index].auth_client_ip
  priority        = var.access_rules[count.index].priority
  rw_permission   = var.access_rules[count.index].rw_permission
  user_permission = var.access_rules[count.index].user_permission
}

resource "tencentcloud_cfs_file_system" "this" {
  name              = var.name
  availability_zone = var.availability_zone
  access_group_id   = tencentcloud_cfs_access_group.this.id
  protocol          = var.protocol
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  storage_type      = var.storage_type
  tags              = local.default_tags
}
