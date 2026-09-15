locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/ckafka"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}


resource "tencentcloud_ckafka_instance" "this" {
  instance_name       = var.instance_name
  zone_id             = var.zone_id
  vpc_id              = var.vpc_id
  subnet_id           = var.subnet_id
  kafka_version       = var.kafka_version
  band_width          = var.band_width
  disk_size           = var.disk_size
  disk_type           = var.disk_type
  partition           = var.partition
  msg_retention_time  = var.msg_retention_time
  specifications_type = var.specifications_type
  instance_type       = var.instance_type
  period              = var.period
  renew_flag          = var.renew_flag
  multi_zone_flag     = var.multi_zone_flag
  zone_ids            = var.multi_zone_flag ? var.zone_ids : null

  dynamic "tags" {
    for_each = local.default_tags
    content {
      key   = tags.key
      value = tags.value
    }
  }

  config {
    auto_create_topic_enable   = var.config.auto_create_topic_enable
    default_num_partitions     = var.config.default_num_partitions
    default_replication_factor = var.config.default_replication_factor
  }
}

resource "tencentcloud_ckafka_topic" "this" {
  for_each = var.topics

  instance_id          = tencentcloud_ckafka_instance.this.id
  topic_name           = each.key
  partition_num        = each.value.partition_num
  replica_num          = each.value.replica_num
  note                 = each.value.note
  enable_white_list    = each.value.enable_white_list
  ip_white_list        = length(each.value.ip_white_list) > 0 ? each.value.ip_white_list : null
  clean_up_policy      = each.value.clean_up_policy
  sync_replica_min_num = each.value.sync_replica_min_num
  retention            = each.value.retention
}
