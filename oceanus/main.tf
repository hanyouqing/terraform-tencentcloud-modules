locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/oceanus"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}


resource "tencentcloud_oceanus_folder" "this" {
  for_each = var.folders

  folder_name   = each.value.folder_name
  parent_id     = each.value.parent_id
  folder_type   = each.value.folder_type
  work_space_id = var.work_space_id
}

resource "tencentcloud_oceanus_job" "this" {
  for_each = var.jobs

  name          = each.value.name
  job_type      = each.value.job_type
  cluster_type  = each.value.cluster_type
  cluster_id    = each.value.cluster_id
  cu_mem        = each.value.cu_mem
  remark        = each.value.remark
  flink_version = each.value.flink_version
  work_space_id = var.work_space_id
  folder_id = coalesce(
    each.value.folder_id,
    try(tencentcloud_oceanus_folder.this[each.value.folder_key].id, null)
  )
}

resource "tencentcloud_oceanus_resource" "this" {
  for_each = var.resources

  name                   = each.value.name
  resource_type          = each.value.resource_type
  remark                 = each.value.remark
  resource_config_remark = each.value.resource_config_remark
  work_space_id          = var.work_space_id
  folder_id = coalesce(
    each.value.folder_id,
    try(tencentcloud_oceanus_folder.this[each.value.folder_key].id, null)
  )

  resource_loc {
    storage_type = 1
    param {
      bucket = each.value.bucket
      path   = each.value.path
      region = each.value.region
    }
  }
}
