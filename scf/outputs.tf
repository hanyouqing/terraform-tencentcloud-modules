
output "function_ids" {
  description = "Map of function keys to IDs"
  value       = { for k, v in tencentcloud_scf_function.this : k => v.id }
}

output "function_names" {
  description = "Map of function keys to names"
  value       = { for k, v in tencentcloud_scf_function.this : k => v.name }
}
