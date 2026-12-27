# Landing Zone Module

Multi-account **Landing Zone** patterns for Tencent Cloud. This module is the **management-account** entry point: it wires the [`organization`](../organization) module and documents the account-baseline stacks you run in each member account.

## Architecture

```text
Management Account (本模块)
├── Organization OUs: Security / Shared / Workloads/{Prod,NonProd}
├── Member accounts (create or invite)
├── Access identities (cross-account assume)
└── SCP / Tag policy guardrails

Member Account baselines (separate Terragrunt / Terraform roots)
├── CAM least-privilege roles
├── KMS / SSM
├── CLS + Monitor alerts
├── VPC + Security Groups (+ optional CCN / VPN)
└── Workload modules (CVM / TKE / CLB / COS / …)
```

## Account model (recommended)

| Account | Purpose | Typical modules |
|---------|---------|-----------------|
| Management | Org + SCP + identities | `organization` |
| Security | Central logs / audit / SOC | `cls`, `monitor`, `cos`, `cam`, `kms` |
| Shared | Shared VPC/DNS/TCR/CDN | `vpc`, `dns`, `tcr`, `cdn`, `ccn` |
| Workload-* | Apps | `vpc`, `security-group`, `cvm`/`tke`, `clb`, `mysql`, … |

## Usage (management account)

```hcl
module "landing_zone" {
  source = "../landing-zone"

  root_node_id = var.root_node_id

  nodes = {
    security  = { name = "Security" }
    shared    = { name = "Shared" }
    workloads = { name = "Workloads" }
    prod = {
      name       = "Prod"
      parent_key = "workloads"
    }
  }

  create_members = {
    security = {
      name           = "lz-security"
      node_key       = "security"
      permission_ids = [1, 2, 4]
    }
  }

  enable_baseline_scp = true
  project             = "landing-zone"
  environment         = "management"
}
```

See also:

- Composed demo: [`../examples/landing-zone`](../examples/landing-zone)
- Terragrunt multi-account: [`../terragrunt/README.md`](../terragrunt/README.md)

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.14.2 |
| <a name="requirement_tencentcloud"></a> [tencentcloud](#requirement\_tencentcloud) | ~> 1.83 |

## Providers

No providers.

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_organization"></a> [organization](#module\_organization) | ../organization | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_baseline_scp_content"></a> [baseline\_scp\_content](#input\_baseline\_scp\_content) | JSON SCP document when enable\_baseline\_scp is true | `string` | `null` | no |
| <a name="input_create_members"></a> [create\_members](#input\_create\_members) | Member accounts to create | <pre>map(object({<br/>    name                 = string<br/>    node_key             = optional(string)<br/>    node_id              = optional(number)<br/>    permission_ids       = list(number)<br/>    policy_type          = optional(string, "Financial")<br/>    remark               = optional(string)<br/>    pay_uin              = optional(string)<br/>    force_delete_account = optional(bool, false)<br/>    tags                 = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_enable_baseline_scp"></a> [enable\_baseline\_scp](#input\_enable\_baseline\_scp) | Attach a baseline deny SCP to the Workloads OU (node key 'workloads') | `bool` | `true` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"management"` | no |
| <a name="input_identities"></a> [identities](#input\_identities) | Cross-account organization identities | <pre>map(object({<br/>    identity_alias_name = string<br/>    description         = optional(string)<br/>    identity_policies = list(object({<br/>      policy_type     = optional(number, 2)<br/>      policy_id       = optional(number)<br/>      policy_name     = optional(string)<br/>      policy_document = optional(string)<br/>    }))<br/>  }))</pre> | <pre>{<br/>  "org-admin": {<br/>    "description": "Admin access into member accounts",<br/>    "identity_alias_name": "OrganizationAdmin",<br/>    "identity_policies": [<br/>      {<br/>        "policy_id": 1,<br/>        "policy_name": "AdministratorAccess",<br/>        "policy_type": 2<br/>      }<br/>    ]<br/>  }<br/>}</pre> | no |
| <a name="input_invited_members"></a> [invited\_members](#input\_invited\_members) | Existing accounts to invite | <pre>map(object({<br/>    member_uin     = number<br/>    name           = string<br/>    node_key       = optional(string)<br/>    node_id        = optional(number)<br/>    permission_ids = list(number)<br/>    policy_type    = optional(string, "Financial")<br/>    is_allow_quit  = optional(string, "Allow")<br/>    remark         = optional(string)<br/>    pay_uin        = optional(string)<br/>    tags           = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_member_identity_attachments"></a> [member\_identity\_attachments](#input\_member\_identity\_attachments) | Optional identity grants onto members | <pre>map(object({<br/>    policy_name  = string<br/>    identity_key = optional(string)<br/>    identity_id  = optional(number)<br/>    member_keys  = optional(list(string), [])<br/>    member_uins  = optional(list(number), [])<br/>    description  = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_nodes"></a> [nodes](#input\_nodes) | OU tree passed to the organization module | <pre>map(object({<br/>    name           = string<br/>    parent_key     = optional(string)<br/>    parent_node_id = optional(number)<br/>    remark         = optional(string)<br/>    tags           = optional(map(string), {})<br/>  }))</pre> | <pre>{<br/>  "nonprod": {<br/>    "name": "NonProd",<br/>    "parent_key": "workloads"<br/>  },<br/>  "prod": {<br/>    "name": "Prod",<br/>    "parent_key": "workloads"<br/>  },<br/>  "security": {<br/>    "name": "Security",<br/>    "remark": "Security / audit"<br/>  },<br/>  "shared": {<br/>    "name": "Shared",<br/>    "remark": "Shared services"<br/>  },<br/>  "workloads": {<br/>    "name": "Workloads",<br/>    "remark": "Application accounts"<br/>  }<br/>}</pre> | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"landing-zone"` | no |
| <a name="input_root_node_id"></a> [root\_node\_id](#input\_root\_node\_id) | Organization root node ID | `number` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |
| <a name="input_workloads_node_key"></a> [workloads\_node\_key](#input\_workloads\_node\_key) | Node key used as SCP target when enable\_baseline\_scp is true | `string` | `"workloads"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_identity_ids"></a> [identity\_ids](#output\_identity\_ids) | Organization identity IDs |
| <a name="output_invited_member_ids"></a> [invited\_member\_ids](#output\_invited\_member\_ids) | Invited member resource IDs |
| <a name="output_manage_policy_ids"></a> [manage\_policy\_ids](#output\_manage\_policy\_ids) | SCP / tag policy IDs |
| <a name="output_member_uins"></a> [member\_uins](#output\_member\_uins) | Created member UINs |
| <a name="output_node_ids"></a> [node\_ids](#output\_node\_ids) | Organization node IDs |
<!-- END_TF_DOCS -->
