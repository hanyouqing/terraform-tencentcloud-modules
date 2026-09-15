output "alarm_policy_ids" {
  description = "Map of alarm policy IDs"
  value       = { for k, v in tencentcloud_monitor_alarm_policy.this : k => v.id }
}

output "notice_id" {
  description = "Alarm notice ID"
  value       = try(tencentcloud_monitor_alarm_notice.this[0].id, null)
}
