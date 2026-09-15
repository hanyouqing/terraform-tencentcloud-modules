output "instance_id" {
  description = "CKafka instance ID"
  value       = tencentcloud_ckafka_instance.this.id
}

output "topic_ids" {
  description = "Map of topic names to IDs"
  value       = { for k, v in tencentcloud_ckafka_topic.this : k => v.id }
}
