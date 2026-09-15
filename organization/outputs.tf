output "node_ids" {
  description = "Map of organization node keys to node IDs"
  value       = { for k, v in tencentcloud_organization_org_node.this : k => tonumber(v.id) }
}

output "member_uins" {
  description = "Map of created member keys to member UINs"
  value       = local.member_uins
}

output "invited_member_ids" {
  description = "Map of invited member keys to resource IDs"
  value       = { for k, v in tencentcloud_invite_organization_member_operation.this : k => v.id }
}

output "identity_ids" {
  description = "Map of identity keys to identity IDs"
  value       = { for k, v in tencentcloud_organization_org_identity.this : k => tonumber(v.id) }
}

output "manage_policy_ids" {
  description = "Map of manage policy keys to policy IDs"
  value       = { for k, v in tencentcloud_organization_org_manage_policy.this : k => tonumber(v.policy_id) }
}

output "policy_target_ids" {
  description = "Map of policy target attachment IDs"
  value       = { for k, v in tencentcloud_organization_org_manage_policy_target.this : k => v.id }
}

output "member_identity_attachment_ids" {
  description = "Map of member identity attachment IDs"
  value       = { for k, v in tencentcloud_organization_org_member_policy_attachment.this : k => v.id }
}
