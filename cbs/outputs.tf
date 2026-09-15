output "disk_ids" {
  description = "Map of CBS disk IDs"
  value       = { for k, v in tencentcloud_cbs_storage.this : k => v.id }
}
