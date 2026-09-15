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
<!-- END_TF_DOCS -->
