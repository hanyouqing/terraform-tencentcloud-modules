output "external_saml_provider_id" {
  description = "External SAML IdP resource ID"
  value       = try(tencentcloud_identity_center_external_saml_identity_provider.this[0].id, null)
}

output "acs_url" {
  description = "ACS URL for configuring enterprise IdP"
  value       = try(tencentcloud_identity_center_external_saml_identity_provider.this[0].acs_url, null)
}

output "user_ids" {
  description = "Map of CIC user IDs"
  value       = { for k, v in tencentcloud_identity_center_user.this : k => v.user_id }
}

output "group_ids" {
  description = "Map of CIC group IDs"
  value       = { for k, v in tencentcloud_identity_center_group.this : k => v.group_id }
}

output "role_configuration_ids" {
  description = "Map of role configuration IDs"
  value = {
    for k, v in tencentcloud_identity_center_role_configuration.this : k => v.role_configuration_id
  }
}

output "role_assignment_ids" {
  description = "Map of role assignment IDs"
  value       = { for k, v in tencentcloud_identity_center_role_assignment.this : k => v.id }
}

output "module_context" {
  description = "Caller context (CIC resources do not support resource tags)"
  value = {
    project     = var.project
    environment = var.environment
    tags        = var.tags
  }
}
