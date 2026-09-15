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
<!-- END_TF_DOCS -->
