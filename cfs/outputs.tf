output "file_system_id" {
  description = "CFS file system ID"
  value       = tencentcloud_cfs_file_system.this.id
}

output "access_group_id" {
  description = "CFS access group ID"
  value       = tencentcloud_cfs_access_group.this.id
}

output "mount_ip" {
  description = "CFS mount IP"
  value       = tencentcloud_cfs_file_system.this.mount_ip
}
