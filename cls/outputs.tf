output "logset_ids" {
  description = "Map of CLS logset IDs"
  value       = { for k, v in tencentcloud_cls_logset.this : k => v.id }
}

output "topic_ids" {
  description = "Map of CLS topic IDs"
  value       = { for k, v in tencentcloud_cls_topic.this : k => v.id }
}
