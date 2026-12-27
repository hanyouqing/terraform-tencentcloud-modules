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

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.14.2 |
| <a name="requirement_tencentcloud"></a> [tencentcloud](#requirement\_tencentcloud) | ~> 1.83 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_tencentcloud"></a> [tencentcloud](#provider\_tencentcloud) | 1.83.31 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [tencentcloud_cam_group.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_group) | resource |
| [tencentcloud_cam_group_membership.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_group_membership) | resource |
| [tencentcloud_cam_group_policy_attachment.custom](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_group_policy_attachment) | resource |
| [tencentcloud_cam_group_policy_attachment.named](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_group_policy_attachment) | resource |
| [tencentcloud_cam_oidc_sso.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_oidc_sso) | resource |
| [tencentcloud_cam_policy.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_policy) | resource |
| [tencentcloud_cam_role.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_role) | resource |
| [tencentcloud_cam_role_policy_attachment_by_name.custom](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_role_policy_attachment_by_name) | resource |
| [tencentcloud_cam_role_policy_attachment_by_name.named](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_role_policy_attachment_by_name) | resource |
| [tencentcloud_cam_role_sso.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_role_sso) | resource |
| [tencentcloud_cam_saml_provider.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_saml_provider) | resource |
| [tencentcloud_cam_user.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_user) | resource |
| [tencentcloud_cam_user_policy_attachment.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_user_policy_attachment) | resource |
| [tencentcloud_cam_user_saml_config.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_user_saml_config) | resource |
| [tencentcloud_cam_policies.group_preset](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/data-sources/cam_policies) | data source |
| [tencentcloud_cam_policies.user_preset](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/data-sources/cam_policies) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_custom_policies"></a> [custom\_policies](#input\_custom\_policies) | Map of custom CAM policies | <pre>map(object({<br/>    description = optional(string, "Managed by Terraform")<br/>    document    = string<br/>  }))</pre> | `{}` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_groups"></a> [groups](#input\_groups) | Map of CAM groups with membership and policy attachments | <pre>map(object({<br/>    remark             = optional(string, "")<br/>    user_keys          = optional(list(string), [])<br/>    user_names         = optional(list(string), [])<br/>    policy_names       = optional(list(string), [])<br/>    custom_policy_keys = optional(list(string), [])<br/>  }))</pre> | `{}` | no |
| <a name="input_oidc_sso"></a> [oidc\_sso](#input\_oidc\_sso) | Account-level CAM user OIDC SSO (singleton). null to skip. Contains secrets — do not commit. | <pre>object({<br/>    authorization_endpoint = string<br/>    client_id              = string<br/>    identity_key           = string<br/>    identity_url           = string<br/>    mapping_filed          = string<br/>    response_mode          = optional(string, "form_post")<br/>    response_type          = optional(string, "id_token")<br/>    scope                  = optional(list(string), ["openid", "email"])<br/>  })</pre> | `null` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_role_sso"></a> [role\_sso](#input\_role\_sso) | OIDC federated identity providers for CAM role SSO (AssumeRoleWithWebIdentity). Contains secrets — do not commit. | <pre>map(object({<br/>    identity_url    = string<br/>    identity_key    = string<br/>    client_ids      = list(string)<br/>    description     = optional(string, "Managed by Terraform")<br/>    auto_rotate_key = optional(number, 0)<br/>  }))</pre> | `{}` | no |
| <a name="input_roles"></a> [roles](#input\_roles) | Map of CAM roles. document is the trust policy JSON. custom\_policy\_keys references keys in custom\_policies. | <pre>map(object({<br/>    description        = optional(string, "Managed by Terraform")<br/>    console_login      = optional(bool, false)<br/>    session_duration   = optional(number, 7200)<br/>    document           = string<br/>    policy_names       = optional(list(string), [])<br/>    custom_policy_keys = optional(list(string), [])<br/>  }))</pre> | `{}` | no |
| <a name="input_saml_providers"></a> [saml\_providers](#input\_saml\_providers) | Map of CAM SAML identity providers (IdP metadata, usually Base64 XML) | <pre>map(object({<br/>    description = optional(string, "Managed by Terraform")<br/>    meta_data   = string<br/>  }))</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |
| <a name="input_user_saml_config"></a> [user\_saml\_config](#input\_user\_saml\_config) | Account-level CAM user SAML SSO config (singleton). null to skip. Contains secrets — do not commit. | <pre>object({<br/>    saml_metadata_document = string<br/>    auxiliary_domain       = optional(string)<br/>    metadata_document_file = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_users"></a> [users](#input\_users) | Map of CAM users (prefer roles / SSO over long-lived users) | <pre>map(object({<br/>    remark              = optional(string, "")<br/>    console_login       = optional(bool, false)<br/>    use_api             = optional(bool, true)<br/>    need_reset_password = optional(bool, true)<br/>    email               = optional(string, null)<br/>    phone_num           = optional(string, null)<br/>    country_code        = optional(string, "86")<br/>    force_delete        = optional(bool, false)<br/>    policy_names        = optional(list(string), [])<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_group_ids"></a> [group\_ids](#output\_group\_ids) | Map of CAM group IDs |
| <a name="output_oidc_sso_id"></a> [oidc\_sso\_id](#output\_oidc\_sso\_id) | CAM OIDC SSO resource ID |
| <a name="output_policy_ids"></a> [policy\_ids](#output\_policy\_ids) | Map of custom policy IDs |
| <a name="output_role_ids"></a> [role\_ids](#output\_role\_ids) | Map of CAM role IDs |
| <a name="output_role_sso_ids"></a> [role\_sso\_ids](#output\_role\_sso\_ids) | Map of CAM role SSO (OIDC) IDs |
| <a name="output_saml_provider_arns"></a> [saml\_provider\_arns](#output\_saml\_provider\_arns) | Map of SAML provider ARNs |
| <a name="output_saml_provider_ids"></a> [saml\_provider\_ids](#output\_saml\_provider\_ids) | Map of SAML provider IDs |
| <a name="output_user_ids"></a> [user\_ids](#output\_user\_ids) | Map of CAM user IDs |
| <a name="output_user_saml_config_id"></a> [user\_saml\_config\_id](#output\_user\_saml\_config\_id) | CAM user SAML config ID |
<!-- END_TF_DOCS -->