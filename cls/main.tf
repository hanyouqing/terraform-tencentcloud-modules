locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/cls"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_cls_logset" "this" {
  for_each = var.logsets

  logset_name = each.value.logset_name
  tags        = merge(local.default_tags, each.value.tags)
}

resource "tencentcloud_cls_topic" "this" {
  for_each = var.topics

  logset_id            = tencentcloud_cls_logset.this[each.value.logset_key].id
  topic_name           = each.value.topic_name
  auto_split           = each.value.auto_split
  max_split_partitions = each.value.max_split_partitions
  partition_count      = each.value.partition_count
  period               = each.value.period
  storage_type         = each.value.storage_type
  describes            = each.value.describes
  hot_period           = each.value.hot_period
  tags                 = local.default_tags
}
