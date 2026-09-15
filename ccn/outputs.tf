output "ccn_id" {
  description = "CCN ID"
  value       = tencentcloud_ccn.this.id
}

output "attachment_ids" {
  description = "Map of attachment IDs"
  value       = { for k, v in tencentcloud_ccn_attachment_v2.this : k => v.id }
}

output "state" {
  description = "CCN state"
  value       = tencentcloud_ccn.this.state
}
