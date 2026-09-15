output "instance_id" {
  description = "TCR instance ID"
  value       = tencentcloud_tcr_instance.this.id
}

output "public_domain" {
  description = "TCR public domain"
  value       = tencentcloud_tcr_instance.this.public_domain
}

output "internal_endpoint" {
  description = "TCR internal endpoint"
  value       = try(tencentcloud_tcr_instance.this.internal_end_point, null)
}

output "namespace_ids" {
  description = "Map of namespace IDs/names"
  value       = { for k, v in tencentcloud_tcr_namespace.this : k => v.id }
}

output "repository_ids" {
  description = "Map of repository IDs"
  value       = { for k, v in tencentcloud_tcr_repository.this : k => v.id }
}
