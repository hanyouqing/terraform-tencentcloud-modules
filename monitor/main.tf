locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/monitor"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_monitor_alarm_notice" "this" {
  count = var.notice_name != null ? 1 : 0

  name            = var.notice_name
  notice_type     = "ALL"
  notice_language = "zh-CN"

  user_notices {
    receiver_type = "USER"
    user_ids      = [for id in var.notice_user_ids : tonumber(id)]
    notice_way    = var.notice_channels
    start_time    = 0
    end_time      = 86399
  }
}

resource "tencentcloud_monitor_alarm_policy" "this" {
  for_each = var.alarm_policies

  policy_name  = each.value.policy_name
  monitor_type = each.value.monitor_type
  enable       = each.value.enable ? 1 : 0
  namespace    = each.value.namespace
  notice_ids = length(each.value.notice_ids) > 0 ? each.value.notice_ids : (
    var.notice_name != null ? [tencentcloud_monitor_alarm_notice.this[0].id] : null
  )

  conditions {
    is_union_rule = 1

    dynamic "rules" {
      for_each = each.value.conditions
      content {
        metric_name      = rules.value.metric_name
        operator         = rules.value.operator
        value            = rules.value.value
        period           = rules.value.period
        continue_period  = rules.value.continue_period
        notice_frequency = rules.value.notice_frequency
        is_power_notice  = 0
      }
    }
  }
}
