output "domain_ids" {
  description = "Map of SES domain IDs"
  value       = { for k, v in tencentcloud_ses_domain.this : k => v.id }
}

output "domain_attributes" {
  description = "DNS records required to verify SES domains"
  value       = { for k, v in tencentcloud_ses_domain.this : k => v.attributes }
}

output "email_address_ids" {
  description = "Map of SES email address IDs"
  value       = { for k, v in tencentcloud_ses_email_address.this : k => v.id }
}
