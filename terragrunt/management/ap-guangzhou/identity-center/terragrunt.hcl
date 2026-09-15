include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "account" {
  path   = find_in_parent_folders("account.hcl")
  expose = true
}

include "region" {
  path   = find_in_parent_folders("region.hcl")
  expose = true
}

terraform {
  source = "${get_repo_root()}//identity-center"
}

locals {
  zone_id         = get_env("TENCENTCLOUD_IDENTITY_CENTER_ZONE_ID")
  saml_metadata   = get_env("TENCENTCLOUD_SAML_METADATA_B64", "")
  admin_policy_id = get_env("TENCENTCLOUD_IC_ADMIN_POLICY_ID", "")
}

inputs = {
  zone_id = local.zone_id

  external_saml_provider = length(local.saml_metadata) > 0 ? {
    sso_status                = "Enabled"
    encoded_metadata_document = local.saml_metadata
  } : null

  # Only create a permission set when a real preset policy id is provided.
  role_configurations = length(local.admin_policy_id) > 0 ? {
    org-admin = {
      role_configuration_name = "OrgAdministrator"
      description             = "Landing Zone admin permission set"
      session_duration        = 3600
      policy_ids              = [tonumber(local.admin_policy_id)]
    }
  } : {}

  project     = "landing-zone"
  environment = "management"
}
