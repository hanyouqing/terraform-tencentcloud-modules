# Terragrunt Layout

Two ready-to-use stacks:

| Stack | Path | Purpose |
|-------|------|---------|
| **basic** | [`basic/`](./basic) | Single-account minimal (VPC / SG / MySQL / Redis / Monitor) |
| **complete** | [`complete/`](./complete) | Enterprise production（数据面 + 搜索/Kafka/APM + EMR/DLC/ClickHouse/Oceanus） |

Also: [`management/`](./management) for organization Landing Zone + Identity Center SAML, [`personal/`](./personal) legacy sample, [`security/`](./security) / [`shared/`](./shared) multi-account placeholders.

## Prerequisites

1. COS state bucket: `<project>-tfstate-<app_id>`
2. Credentials:

```bash
export TENCENTCLOUD_SECRET_ID=...
export TENCENTCLOUD_SECRET_KEY=...
export TENCENTCLOUD_APP_ID=1250000000
```

3. Edit `*/account.hcl` APPID if needed.

## Basic stack

```bash
cd terragrunt/basic/ap-guangzhou/dev
terragrunt run-all plan
terragrunt run-all apply
```

## Complete (enterprise) stack

Includes data plane (MySQL/PG/Redis/ES/CKafka), observability (CLS/APM/Monitor),
and big-data / stream units: `emr`, `dlc`, `clickhouse`, `oceanus`.

```bash
cd terragrunt/complete/ap-guangzhou/prod
# set secrets via env for DB / ES / EMR / ClickHouse / Oceanus
terragrunt run-all plan
terragrunt run-all apply
```

Organization (management account):

```bash
export TENCENTCLOUD_ORG_ROOT_NODE_ID=<root_node_id>
cd terragrunt/management/ap-guangzhou/org
terragrunt plan

# Identity Center SAML (zone_id required; metadata/policy id optional)
export TENCENTCLOUD_IDENTITY_CENTER_ZONE_ID=z-xxxxxxxx
export TENCENTCLOUD_SAML_METADATA_B64=...          # optional
export TENCENTCLOUD_IC_ADMIN_POLICY_ID=1234567890  # optional preset policy id
cd ../identity-center
terragrunt plan
```

## Layers

| File | Purpose |
|------|---------|
| `root.hcl` | COS backend, provider generation, shared tags |
| `account.hcl` | Account name + APPID |
| `region.hcl` | Region |
| `env.hcl` | Environment + project |
| `_envcommon/*.hcl` | Reusable unit inputs / dependencies |
