locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/cos"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_cos_bucket" "this" {
  for_each = var.buckets

  bucket                     = each.value.bucket
  acl                        = each.value.acl
  versioning_enable          = each.value.versioning_enable
  force_clean                = each.value.force_clean
  multi_az                   = each.value.multi_az
  enable_intelligent_tiering = each.value.enable_intelligent_tiering
  encryption_algorithm       = each.value.encryption_algorithm

  dynamic "lifecycle_rules" {
    for_each = each.value.lifecycle_rules
    content {
      filter_prefix = lifecycle_rules.value.filter_prefix
      id            = lifecycle_rules.value.id

      dynamic "expiration" {
        for_each = lifecycle_rules.value.expiration_days != null ? [lifecycle_rules.value.expiration_days] : []
        content {
          days = expiration.value
        }
      }

      dynamic "transition" {
        for_each = lifecycle_rules.value.transition
        content {
          days          = transition.value.days
          storage_class = transition.value.storage_class
        }
      }

      dynamic "non_current_expiration" {
        for_each = lifecycle_rules.value.noncurrent_version_expiration_days != null ? [lifecycle_rules.value.noncurrent_version_expiration_days] : []
        content {
          non_current_days = non_current_expiration.value
        }
      }
    }
  }

  tags = local.default_tags
}
