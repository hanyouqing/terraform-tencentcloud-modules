output "key_ids" {
  description = "Map of KMS key IDs"
  value       = { for k, v in tencentcloud_kms_key.this : k => v.id }
}

output "secret_names" {
  description = "Map of SSM secret names"
  value       = { for k, v in tencentcloud_ssm_secret.this : k => v.secret_name }
}
