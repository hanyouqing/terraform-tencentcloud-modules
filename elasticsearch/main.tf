locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/elasticsearch"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}


resource "tencentcloud_elasticsearch_instance" "this" {
  instance_name       = var.instance_name
  availability_zone   = var.availability_zone
  version             = var.elasticsearch_version
  vpc_id              = var.vpc_id
  subnet_id           = var.subnet_id
  password            = var.password
  license_type        = var.license_type
  basic_security_type = var.basic_security_type
  charge_type         = var.charge_type
  tags                = local.default_tags

  dynamic "node_info_list" {
    for_each = var.node_info_list
    content {
      node_num  = node_info_list.value.node_num
      node_type = node_info_list.value.node_type
      type      = node_info_list.value.type
      disk_size = node_info_list.value.disk_size
      disk_type = node_info_list.value.disk_type
      encrypt   = node_info_list.value.encrypt
    }
  }

  dynamic "web_node_type_info" {
    for_each = var.web_node != null ? [var.web_node] : []
    content {
      node_num  = web_node_type_info.value.node_num
      node_type = web_node_type_info.value.node_type
    }
  }

  dynamic "es_acl" {
    for_each = length(var.acl_white_list) > 0 ? [1] : []
    content {
      white_list = var.acl_white_list
    }
  }

  dynamic "cos_backup" {
    for_each = var.cos_backup != null ? [var.cos_backup] : []
    content {
      is_auto_backup = cos_backup.value.is_auto_backup
      backup_time    = cos_backup.value.backup_time
    }
  }
}
