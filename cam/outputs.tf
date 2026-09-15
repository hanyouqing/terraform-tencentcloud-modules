output "role_ids" {
  description = "Map of CAM role IDs"
  value       = { for k, v in tencentcloud_cam_role.this : k => v.id }
}

output "policy_ids" {
  description = "Map of custom policy IDs"
  value       = { for k, v in tencentcloud_cam_policy.this : k => v.id }
}

output "user_ids" {
  description = "Map of CAM user IDs"
  value       = { for k, v in tencentcloud_cam_user.this : k => v.id }
}

output "group_ids" {
  description = "Map of CAM group IDs"
  value       = { for k, v in tencentcloud_cam_group.this : k => v.id }
}

output "saml_provider_ids" {
  description = "Map of SAML provider IDs"
  value       = { for k, v in tencentcloud_cam_saml_provider.this : k => v.id }
}

output "saml_provider_arns" {
  description = "Map of SAML provider ARNs"
  value       = { for k, v in tencentcloud_cam_saml_provider.this : k => v.provider_arn }
}

output "oidc_sso_id" {
  description = "CAM OIDC SSO resource ID"
  value       = try(tencentcloud_cam_oidc_sso.this[0].id, null)
}

output "role_sso_ids" {
  description = "Map of CAM role SSO (OIDC) IDs"
  value       = { for k, v in tencentcloud_cam_role_sso.this : k => v.id }
}

output "user_saml_config_id" {
  description = "CAM user SAML config ID"
  value       = try(tencentcloud_cam_user_saml_config.this[0].id, null)
}
