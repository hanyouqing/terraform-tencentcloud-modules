output "clb_id" {
  description = "CLB instance ID"
  value       = tencentcloud_clb_instance.this.id
}

output "clb_vip" {
  description = "CLB VIP addresses"
  value       = tencentcloud_clb_instance.this.clb_vips
}

output "listener_ids" {
  description = "Map of listener IDs"
  value       = { for k, v in tencentcloud_clb_listener.this : k => v.listener_id }
}
