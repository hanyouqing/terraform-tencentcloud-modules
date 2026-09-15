output "node_ids" {
  description = "Organization node IDs"
  value       = module.organization.node_ids
}

output "member_uins" {
  description = "Created member UINs"
  value       = module.organization.member_uins
}

output "invited_member_ids" {
  description = "Invited member resource IDs"
  value       = module.organization.invited_member_ids
}

output "identity_ids" {
  description = "Organization identity IDs"
  value       = module.organization.identity_ids
}

output "manage_policy_ids" {
  description = "SCP / tag policy IDs"
  value       = module.organization.manage_policy_ids
}
