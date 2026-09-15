output "instance_ids" {
  description = "List of CVM instance IDs"
  value       = tencentcloud_instance.this[*].id
}

output "instance_private_ips" {
  description = "Private IPs"
  value       = tencentcloud_instance.this[*].private_ip
}

output "instance_public_ips" {
  description = "Public IPs (empty when allocate_public_ip is false)"
  value       = tencentcloud_instance.this[*].public_ip
}

output "instance_names" {
  description = "Instance names"
  value       = tencentcloud_instance.this[*].instance_name
}
