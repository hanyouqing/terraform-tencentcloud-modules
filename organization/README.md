# Organization Module

Tencent Cloud **企业组织** (Organization) for multi-account Landing Zone:

- OU / 部门节点 (`org_node`)
- 创建成员账号 (`org_member`) / 邀请已有账号 (`invite_organization_member_operation`)
- 访问身份 (`org_identity`) 与成员授权
- 服务控制策略 SCP / 标签策略 (`org_manage_policy` + `org_manage_policy_target`)

> 组织本体通常在控制台开通；本模块接管 OU、成员、SCP 与跨账号身份。`root_node_id` 从控制台或 `DescribeOrganizationNodes` 获取。

## Usage

```hcl
module "organization" {
  source = "git::https://github.com/hanyouqing/terraform-tencentcloud-modules.git//organization?ref=v1.0.0"

  root_node_id = 2000000

  nodes = {
    security = { name = "Security" }
    shared   = { name = "Shared" }
    workloads = { name = "Workloads" }
    prod = {
      name       = "Prod"
      parent_key = "workloads"
    }
  }

  members = {
    security = {
      name           = "lz-security"
      node_key       = "security"
      permission_ids = [1, 2, 4]
    }
  }

  manage_policies = {
    deny-leave = {
      name        = "DenyLeaveOrganization"
      description = "Prevent members from leaving the organization"
      content = jsonencode({
        version = "2.0"
        statement = [{
          effect = "deny"
          action = [
            "organization:QuitOrganization",
          ]
          resource = ["*"]
        }]
      })
    }
  }

  policy_targets = {
    workloads-scp = {
      policy_key  = "deny-leave"
      target_type = "NODE"
      node_key    = "workloads"
    }
  }

  project     = "landing-zone"
  environment = "management"
}
```

## Examples

- [`examples/basic`](./examples/basic) — OU tree only
- [`examples/complete`](./examples/complete) — members, identities, SCPs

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
| [tencentcloud_invite_organization_member_operation.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/invite_organization_member_operation) | resource |
| [tencentcloud_organization_org_identity.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/organization_org_identity) | resource |
| [tencentcloud_organization_org_manage_policy.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/organization_org_manage_policy) | resource |
| [tencentcloud_organization_org_manage_policy_target.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/organization_org_manage_policy_target) | resource |
| [tencentcloud_organization_org_member.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/organization_org_member) | resource |
| [tencentcloud_organization_org_member_policy_attachment.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/organization_org_member_policy_attachment) | resource |
| [tencentcloud_organization_org_node.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/organization_org_node) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_identities"></a> [identities](#input\_identities) | Organization access identities (cross-account assume roles) for member accounts. | <pre>map(object({<br/>    identity_alias_name = string<br/>    description         = optional(string)<br/>    identity_policies = list(object({<br/>      policy_type     = optional(number, 2)<br/>      policy_id       = optional(number)<br/>      policy_name     = optional(string)<br/>      policy_document = optional(string)<br/>    }))<br/>  }))</pre> | `{}` | no |
| <a name="input_invited_members"></a> [invited\_members](#input\_invited\_members) | Invite existing Tencent Cloud accounts into the organization. | <pre>map(object({<br/>    member_uin     = number<br/>    name           = string<br/>    node_key       = optional(string)<br/>    node_id        = optional(number)<br/>    permission_ids = list(number)<br/>    policy_type    = optional(string, "Financial")<br/>    is_allow_quit  = optional(string, "Allow")<br/>    remark         = optional(string)<br/>    pay_uin        = optional(string)<br/>    tags           = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_manage_policies"></a> [manage\_policies](#input\_manage\_policies) | Organization SCPs / tag policies (org\_manage\_policy). | <pre>map(object({<br/>    name        = string<br/>    content     = string<br/>    type        = optional(string, "SERVICE_CONTROL_POLICY")<br/>    description = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_member_identity_attachments"></a> [member\_identity\_attachments](#input\_member\_identity\_attachments) | Grant organization identities to member accounts (up to 10 UINs per attachment). | <pre>map(object({<br/>    policy_name  = string<br/>    identity_key = optional(string)<br/>    identity_id  = optional(number)<br/>    member_keys  = optional(list(string), [])<br/>    member_uins  = optional(list(number), [])<br/>    description  = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_members"></a> [members](#input\_members) | Create new organization member accounts (CreateOrganizationMember). | <pre>map(object({<br/>    name                 = string<br/>    node_key             = optional(string)<br/>    node_id              = optional(number)<br/>    permission_ids       = list(number)<br/>    policy_type          = optional(string, "Financial")<br/>    remark               = optional(string)<br/>    pay_uin              = optional(string)<br/>    force_delete_account = optional(bool, false)<br/>    is_modify_nick_name  = optional(number)<br/>    record_id            = optional(number)<br/>    tags                 = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_nodes"></a> [nodes](#input\_nodes) | Organization units (departments). parent\_key references another key in this map; otherwise parent\_node\_id or root\_node\_id is used. | <pre>map(object({<br/>    name           = string<br/>    parent_key     = optional(string)<br/>    parent_node_id = optional(number)<br/>    remark         = optional(string)<br/>    tags           = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_policy_targets"></a> [policy\_targets](#input\_policy\_targets) | Attach manage policies to NODE (OU) or MEMBER. Use node\_key/member\_key from this module or explicit target\_id. | <pre>map(object({<br/>    policy_key  = string<br/>    target_type = string<br/>    target_id   = optional(number)<br/>    node_key    = optional(string)<br/>    member_key  = optional(string)<br/>    policy_type = optional(string, "SERVICE_CONTROL_POLICY")<br/>  }))</pre> | `{}` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_root_node_id"></a> [root\_node\_id](#input\_root\_node\_id) | Root / parent organization node ID (from console or DescribeOrganizationNodes). Used when a node has neither parent\_key nor parent\_node\_id. | `number` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_identity_ids"></a> [identity\_ids](#output\_identity\_ids) | Map of identity keys to identity IDs |
| <a name="output_invited_member_ids"></a> [invited\_member\_ids](#output\_invited\_member\_ids) | Map of invited member keys to resource IDs |
| <a name="output_manage_policy_ids"></a> [manage\_policy\_ids](#output\_manage\_policy\_ids) | Map of manage policy keys to policy IDs |
| <a name="output_member_identity_attachment_ids"></a> [member\_identity\_attachment\_ids](#output\_member\_identity\_attachment\_ids) | Map of member identity attachment IDs |
| <a name="output_member_uins"></a> [member\_uins](#output\_member\_uins) | Map of created member keys to member UINs |
| <a name="output_node_ids"></a> [node\_ids](#output\_node\_ids) | Map of organization node keys to node IDs |
| <a name="output_policy_target_ids"></a> [policy\_target\_ids](#output\_policy\_target\_ids) | Map of policy target attachment IDs |
<!-- END_TF_DOCS -->
