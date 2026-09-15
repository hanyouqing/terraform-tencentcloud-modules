output "domain_ids" {
  description = "Map of CDN domain resource IDs"
  value       = { for k, v in tencentcloud_cdn_domain.this : k => v.id }
}

output "domains" {
  description = "Map of CDN domain names"
  value       = { for k, v in tencentcloud_cdn_domain.this : k => v.domain }
}
