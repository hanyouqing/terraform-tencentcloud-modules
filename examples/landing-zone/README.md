# Landing Zone

Enterprise multi-account Landing Zone demo with two optional layers:

1. **Organization (management account)** — OUs + baseline SCP via [`landing-zone`](../../landing-zone) / [`organization`](../../organization)
2. **Account baseline (member/workload account)** — VPC, SG, bastion/app CVM, COS logs, CAM role

Production tip: split layers into separate Terraform roots / Terragrunt accounts with different credentials. See [`terragrunt/README.md`](../../terragrunt/README.md).

## Commands

```bash
export TENCENTCLOUD_SECRET_ID=...
export TENCENTCLOUD_SECRET_KEY=...

cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars

# Workload baseline only (default)
terraform init && terraform plan

# Also create organization OUs (management account)
terraform plan -var='enable_organization=true' -var='root_node_id=2000000'
```

## Recommended OU layout

```text
Root
├── Security
├── Shared
└── Workloads
    ├── Prod
    └── NonProd
```
