# CAM Module (IAM)

Cloud Access Management: users, groups, roles, policies, plus **SAML / OIDC SSO**.

## Capabilities

| Capability | Input | Resource |
|------------|-------|----------|
| Custom policies | `custom_policies` | `tencentcloud_cam_policy` |
| Roles + attachments | `roles` | `tencentcloud_cam_role` |
| Users + attachments | `users` | `tencentcloud_cam_user` |
| Groups + membership | `groups` | `tencentcloud_cam_group` / `_membership` |
| SAML IdP (role federation) | `saml_providers` | `tencentcloud_cam_saml_provider` |
| User SAML SSO | `user_saml_config` | `tencentcloud_cam_user_saml_config` |
| User OIDC SSO | `oidc_sso` | `tencentcloud_cam_oidc_sso` |
| Role OIDC SSO | `role_sso` | `tencentcloud_cam_role_sso` |

For **Organization multi-account SSO** (Identity Center / CIC), use [`../identity-center`](../identity-center).

## SAML role trust example

```hcl
saml_providers = {
  okta = {
    description = "Okta IdP"
    meta_data   = var.okta_metadata_base64
  }
}

roles = {
  okta-admin = {
    description = "SAML federated admin"
    document = jsonencode({
      version = "2.0"
      statement = [{
        effect = "allow"
        action = ["name/sts:AssumeRoleWithSAML"]
        principal = {
          qcs = ["qcs::cam::uin/${var.account_uin}:saml-provider/okta"]
        }
      }]
    })
    policy_names = ["QcloudAdministratorAccess"]
  }
}
```
