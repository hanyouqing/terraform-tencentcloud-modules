# Identity Center (CIC) Module

Enterprise SSO for Tencent Cloud Organization — SAML IdP, users/groups, permission sets, and account assignments.

## Capabilities

| Capability | Resource |
|------------|----------|
| External SAML IdP | `tencentcloud_identity_center_external_saml_identity_provider` |
| Users / Groups | `tencentcloud_identity_center_user` / `_group` |
| Membership | `tencentcloud_identity_center_user_group_attachment` |
| Permission sets | `tencentcloud_identity_center_role_configuration` + policy attachments |
| Account access | `tencentcloud_identity_center_role_assignment` |

Requires Organization + Identity Center zone (`zone_id`). For single-account CAM SAML/OIDC, use [`../cam`](../cam).

## Examples

- [`examples/basic`](./examples/basic) — SAML IdP + Admin permission set
- [`examples/complete`](./examples/complete) — users/groups + assignments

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
| [tencentcloud_identity_center_external_saml_identity_provider.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/identity_center_external_saml_identity_provider) | resource |
| [tencentcloud_identity_center_group.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/identity_center_group) | resource |
| [tencentcloud_identity_center_role_assignment.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/identity_center_role_assignment) | resource |
| [tencentcloud_identity_center_role_configuration.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/identity_center_role_configuration) | resource |
| [tencentcloud_identity_center_role_configuration_permission_custom_policy_attachment.custom](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/identity_center_role_configuration_permission_custom_policy_attachment) | resource |
| [tencentcloud_identity_center_role_configuration_permission_policy_attachment.preset](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/identity_center_role_configuration_permission_policy_attachment) | resource |
| [tencentcloud_identity_center_user.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/identity_center_user) | resource |
| [tencentcloud_identity_center_user_group_attachment.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/identity_center_user_group_attachment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_external_saml_provider"></a> [external\_saml\_provider](#input\_external\_saml\_provider) | External SAML IdP for Identity Center. Prefer encoded\_metadata\_document from enterprise IdP. | <pre>object({<br/>    sso_status                = optional(string, "Enabled")<br/>    encoded_metadata_document = optional(string)<br/>    entity_id                 = optional(string)<br/>    login_url                 = optional(string)<br/>    x509_certificate          = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_groups"></a> [groups](#input\_groups) | Map of CIC groups | <pre>map(object({<br/>    group_name  = string<br/>    description = optional(string)<br/>    group_type  = optional(string, "Manual")<br/>  }))</pre> | `{}` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_role_assignments"></a> [role\_assignments](#input\_role\_assignments) | Assign role configurations to CIC users/groups on org accounts | <pre>map(object({<br/>    principal_type         = string<br/>    principal_key          = optional(string)<br/>    principal_id           = optional(string)<br/>    role_configuration_key = optional(string)<br/>    role_configuration_id  = optional(string)<br/>    target_type            = string<br/>    target_uin             = number<br/>    deprovision_strategy   = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_role_configurations"></a> [role\_configurations](#input\_role\_configurations) | Permission sets (role configurations) with preset policy IDs and/or custom policy documents | <pre>map(object({<br/>    role_configuration_name = string<br/>    description             = optional(string)<br/>    relay_state             = optional(string)<br/>    session_duration        = optional(number, 3600)<br/>    policy_ids              = optional(list(number), [])<br/>    custom_policies = optional(map(object({<br/>      document = string<br/>    })), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |
| <a name="input_user_group_attachments"></a> [user\_group\_attachments](#input\_user\_group\_attachments) | Attach users to groups (prefer keys from users/groups maps) | <pre>map(object({<br/>    user_key  = optional(string)<br/>    user_id   = optional(string)<br/>    group_key = optional(string)<br/>    group_id  = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_users"></a> [users](#input\_users) | Map of CIC users | <pre>map(object({<br/>    user_name    = string<br/>    description  = optional(string)<br/>    display_name = optional(string)<br/>    email        = optional(string)<br/>    first_name   = optional(string)<br/>    last_name    = optional(string)<br/>    user_status  = optional(string, "Enabled")<br/>  }))</pre> | `{}` | no |
| <a name="input_zone_id"></a> [zone\_id](#input\_zone\_id) | Identity Center zone ID (z-xxxxxxxx) | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_acs_url"></a> [acs\_url](#output\_acs\_url) | ACS URL for configuring enterprise IdP |
| <a name="output_external_saml_provider_id"></a> [external\_saml\_provider\_id](#output\_external\_saml\_provider\_id) | External SAML IdP resource ID |
| <a name="output_group_ids"></a> [group\_ids](#output\_group\_ids) | Map of CIC group IDs |
| <a name="output_module_context"></a> [module\_context](#output\_module\_context) | Caller context (CIC resources do not support resource tags) |
| <a name="output_role_assignment_ids"></a> [role\_assignment\_ids](#output\_role\_assignment\_ids) | Map of role assignment IDs |
| <a name="output_role_configuration_ids"></a> [role\_configuration\_ids](#output\_role\_configuration\_ids) | Map of role configuration IDs |
| <a name="output_user_ids"></a> [user\_ids](#output\_user\_ids) | Map of CIC user IDs |
<!-- END_TF_DOCS -->