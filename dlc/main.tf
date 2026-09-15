locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/dlc"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}


resource "tencentcloud_dlc_data_engine" "this" {
  engine_type        = var.engine_type
  data_engine_name   = var.data_engine_name
  cluster_type       = var.cluster_type
  mode               = var.mode
  auto_resume        = var.auto_resume
  size               = var.size
  min_clusters       = var.min_clusters
  max_clusters       = var.max_clusters
  cidr_block         = var.cidr_block
  message            = var.message
  image_version_name = var.image_version_name
  engine_exec_type   = var.engine_exec_type
  engine_generation  = var.engine_generation

  dynamic "session_resource_template" {
    for_each = var.session_resource_template != null ? [var.session_resource_template] : []
    content {
      driver_size          = session_resource_template.value.driver_size
      executor_size        = session_resource_template.value.executor_size
      executor_nums        = session_resource_template.value.executor_nums
      executor_max_numbers = session_resource_template.value.executor_max_numbers
    }
  }

  dynamic "tags" {
    for_each = local.default_tags
    content {
      tag_key   = tags.key
      tag_value = tags.value
    }
  }
}
