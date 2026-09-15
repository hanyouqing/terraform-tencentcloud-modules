output "instance_ids" {
  description = "Map of Lighthouse instance IDs"
  value       = { for k, v in tencentcloud_lighthouse_instance.this : k => v.id }
}

output "public_addresses" {
  description = "Map of public addresses"
  value       = { for k, v in tencentcloud_lighthouse_instance.this : k => v.public_addresses }
}

output "private_addresses" {
  description = "Map of private addresses"
  value       = { for k, v in tencentcloud_lighthouse_instance.this : k => v.private_addresses }
}

output "firewall_template_id" {
  description = "Firewall template ID"
  value       = try(tencentcloud_lighthouse_firewall_template.this[0].id, null)
}
