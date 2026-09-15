locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/cbs"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_cbs_storage" "this" {
  for_each = var.disks

  storage_name           = coalesce(each.value.disk_name, each.key)
  storage_type           = each.value.storage_type
  storage_size           = each.value.storage_size
  availability_zone      = each.value.availability_zone
  encrypt                = each.value.encrypt
  charge_type            = each.value.charge_type
  snapshot_id            = each.value.snapshot_id
  throughput_performance = each.value.throughput_performance
  tags                   = local.default_tags
}

resource "tencentcloud_cbs_storage_attachment" "this" {
  for_each = {
    for k, v in var.disks : k => v
    if v.attach_instance_id != null
  }

  storage_id  = tencentcloud_cbs_storage.this[each.key].id
  instance_id = each.value.attach_instance_id
}
