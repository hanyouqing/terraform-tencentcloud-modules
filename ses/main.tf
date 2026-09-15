locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/ses"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_ses_domain" "this" {
  for_each = var.domains

  email_identity = each.value.email_identity
  dkim_option    = each.value.dkim_option

  dynamic "tag_list" {
    for_each = local.default_tags
    content {
      tag_key   = tag_list.key
      tag_value = tag_list.value
    }
  }
}

resource "tencentcloud_ses_email_address" "this" {
  for_each = var.email_addresses

  email_address     = each.value.email_address
  email_sender_name = each.value.email_sender_name
  smtp_password     = each.value.smtp_password
}
