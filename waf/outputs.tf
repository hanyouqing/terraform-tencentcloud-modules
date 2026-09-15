output "saas_domain_ids" {
  description = "Map of WAF SaaS domain resource IDs"
  value       = { for k, v in tencentcloud_waf_saas_domain.this : k => v.id }
}

output "domain_ids" {
  description = "Map of WAF domain IDs"
  value       = { for k, v in tencentcloud_waf_saas_domain.this : k => v.domain_id }
}
