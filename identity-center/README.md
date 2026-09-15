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
