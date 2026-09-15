locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/scf"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}


resource "tencentcloud_scf_function" "this" {
  for_each = var.functions

  name              = each.value.name
  handler           = each.value.handler
  runtime           = each.value.runtime
  description       = each.value.description
  mem_size          = each.value.mem_size
  timeout           = each.value.timeout
  namespace         = each.value.namespace
  zip_file          = each.value.zip_file
  cos_bucket_name   = each.value.cos_bucket_name
  cos_object_name   = each.value.cos_object_name
  cos_bucket_region = each.value.cos_bucket_region
  vpc_id            = each.value.vpc_id
  subnet_id         = each.value.subnet_id
  enable_public_net = each.value.enable_public_net
  environment       = length(each.value.environment) > 0 ? each.value.environment : null
  tags              = merge(local.default_tags, each.value.tags)
}
