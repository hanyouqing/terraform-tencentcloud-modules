
output "folder_ids" {
  description = "Map of folder keys to IDs"
  value       = { for k, v in tencentcloud_oceanus_folder.this : k => v.id }
}

output "job_ids" {
  description = "Map of job keys to IDs"
  value       = { for k, v in tencentcloud_oceanus_job.this : k => v.id }
}

output "resource_ids" {
  description = "Map of resource keys to IDs"
  value       = { for k, v in tencentcloud_oceanus_resource.this : k => v.id }
}
