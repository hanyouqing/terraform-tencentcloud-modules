output "dnspod_record_ids" {
  description = "Map of DNSPod record IDs"
  value       = { for k, v in tencentcloud_dnspod_record.this : k => v.id }
}

output "private_zone_ids" {
  description = "Map of private DNS zone IDs"
  value       = { for k, v in tencentcloud_private_dns_zone.this : k => v.id }
}

output "private_record_ids" {
  description = "Map of private DNS record IDs"
  value       = { for k, v in tencentcloud_private_dns_record.this : k => v.id }
}
