# Terraform Tencent Cloud Modules

Enterprise-grade Terraform modules for [Tencent Cloud](https://cloud.tencent.com/), modeled after [`terraform-oci-modules`](https://github.com/hanyouqing/terraform-oci-modules).

| Item | Value |
|------|-------|
| Terraform | `>= 1.14.2` |
| Provider | `tencentcloudstack/tencentcloud` `~> 1.83` |
| Layout | Module-per-service + `examples/` + Terragrunt stacks |

## Business Coverage Matrix

对照完整业务系统常用能力：

| 业务能力 | 覆盖 | 模块 |
|----------|------|------|
| 日志 | ✅ | [`cls`](./cls) |
| 监控 / 告警 | ✅ | [`monitor`](./monitor) |
| 云主机 CVM | ✅ | [`cvm`](./cvm) |
| 轻量服务器 | ✅ | [`lighthouse`](./lighthouse) |
| VPC | ✅ | [`vpc`](./vpc) |
| 安全组 | ✅ | [`security-group`](./security-group) |
| 堡垒机 | ✅ | [`bastion`](./bastion) |
| VPN | ✅ | [`vpn`](./vpn) |
| 海外/境内专线网关 | ✅ | [`dc`](./dc)（物理专线电路通常控制台下单） |
| 高速通道 CCN | ✅ | [`ccn`](./ccn) |
| 负载均衡 | ✅ | [`clb`](./clb) |
| WAF | ✅ | [`waf`](./waf) |
| CDN | ✅ | [`cdn`](./cdn) |
| DNS（公网 DNSPod + 私有域） | ✅ | [`dns`](./dns) |
| Kubernetes (TKE) | ✅ | [`tke`](./tke) |
| 代码/镜像仓库 | ✅ | [`tcr`](./tcr)（容器镜像）；Git/CODING 见 [`cicd`](./cicd) |
| CI/CD | ⚠️ | [`cicd`](./cicd)（`examples/basic` + `examples/complete`）+ `.github/workflows`；CODING 非 TF 一等资源 |
| 邮件服务 SES | ✅ | [`ses`](./ses) |
| 对象存储 / 块存储 / 文件存储 | ✅ | [`cos`](./cos) [`cbs`](./cbs) [`cfs`](./cfs) |
| MySQL / PostgreSQL (RDS) | ✅ | [`mysql`](./mysql) [`postgresql`](./postgresql) |
| Redis | ✅ | [`redis`](./redis) |
| 搜索 (Elasticsearch) | ✅ | [`elasticsearch`](./elasticsearch) |
| Kafka (CKafka) | ✅ | [`ckafka`](./ckafka) |
| 性能监控 APM | ✅ | [`apm`](./apm) |
| 监控告警 / 日志 | ✅ | [`monitor`](./monitor) [`cls`](./cls) |
| 大数据 EMR | ✅ | [`emr`](./emr) |
| 数据湖计算 DLC | ✅ | [`dlc`](./dlc) |
| ClickHouse 数仓 | ✅ | [`clickhouse`](./clickhouse) |
| 流计算 Oceanus | ✅ | [`oceanus`](./oceanus) |
| 云函数 SCF | ✅ | [`scf`](./scf) |
| AI / LLM | ⚠️ | [`ai`](./ai) 文档模式（TI-ONE/混元/TokenHub 非 TF 一等资源；推理用 TKE GPU + TCR） |
| IAM / CAM | ✅ | [`cam`](./cam)（用户/组/角色/策略 + SAML IdP + OIDC SSO） |
| SAML / 企业 SSO | ✅ | [`cam`](./cam)（账号级）+ [`identity-center`](./identity-center)（组织 CIC） |
| KMS | ✅ | [`kms`](./kms) |
| 组织 / 多账号 | ✅ | [`organization`](./organization) |
| Landing Zone | ✅ | [`landing-zone`](./landing-zone) + [`examples/landing-zone`](./examples/landing-zone) |
| 组合示例 | ✅ | [`examples/basic`](./examples/basic) / [`examples/complete`](./examples/complete) |
| Terragrunt 栈 | ✅ | [`terragrunt/basic`](./terragrunt/basic) / [`terragrunt/complete`](./terragrunt/complete) |

## Modules

### Governance & Multi-Account
| Module | Service |
|--------|---------|
| [`organization`](./organization) | 企业组织 OU / 成员 / 邀请 / 身份 / SCP |
| [`landing-zone`](./landing-zone) | Landing Zone（管理账号编排 organization） |
| [`cam`](./cam) | CAM IAM（用户/组/角色/策略/SAML/OIDC） |
| [`identity-center`](./identity-center) | 组织 Identity Center（CIC SAML SSO） |
| [`kms`](./kms) | KMS / SSM |

### Network & Security
| Module | Service |
|--------|---------|
| [`vpc`](./vpc) | VPC, subnets, NAT |
| [`security-group`](./security-group) | Security groups |
| [`vpn`](./vpn) | Site-to-site VPN |
| [`ccn`](./ccn) | Cloud Connect Network |
| [`dc`](./dc) | Direct Connect Gateway |
| [`bastion`](./bastion) | Bastion Host (DASB) |
| [`waf`](./waf) | WAF SaaS domains |

### Compute & Containers
| Module | Service |
|--------|---------|
| [`cvm`](./cvm) | Cloud Virtual Machine |
| [`lighthouse`](./lighthouse) | Lighthouse |
| [`tke`](./tke) | Tencent Kubernetes Engine |
| [`cbs`](./cbs) | Cloud Block Storage |
| [`cfs`](./cfs) | Cloud File Storage |

### Data & Messaging Edge
| Module | Service |
|--------|---------|
| [`mysql`](./mysql) | TencentDB MySQL |
| [`postgresql`](./postgresql) | TencentDB PostgreSQL |
| [`redis`](./redis) | TencentDB Redis |
| [`elasticsearch`](./elasticsearch) | Elasticsearch (search) |
| [`ckafka`](./ckafka) | CKafka |
| [`cos`](./cos) | COS |
| [`clb`](./clb) | CLB |
| [`cdn`](./cdn) | CDN |
| [`dns`](./dns) | DNSPod + Private DNS |
| [`ses`](./ses) | Simple Email Service |

### Big Data / Stream / AI
| Module | Service |
|--------|---------|
| [`emr`](./emr) | Elastic MapReduce |
| [`dlc`](./dlc) | Data Lake Compute |
| [`clickhouse`](./clickhouse) | ClickHouse (CDWCH) |
| [`oceanus`](./oceanus) | Oceanus (Flink) |
| [`scf`](./scf) | Serverless Cloud Function |
| [`ai`](./ai) | AI / LLM patterns (docs) |

### Platform / Observability / DevOps
| Module | Service |
|--------|---------|
| [`cls`](./cls) | CLS logging |
| [`monitor`](./monitor) | Cloud Monitor alarms |
| [`apm`](./apm) | Application Performance Monitoring |
| [`tcr`](./tcr) | Container Registry |
| [`cicd`](./cicd) | CI/CD patterns (docs + examples) |

## Design Principles

- **No provider/backend inside modules** — Terragrunt / root modules own that.
- **Secure defaults** — empty SG ingress, private CVM/COS, MySQL destroy protection.
- **Strict typing + validation** — CIDRs, enums, and size constraints.
- **Consistent tags** — `ManagedBy`, `Module`, `Project`, `Environment`.
- **Examples** — every resource module ships `examples/basic` and `examples/complete`.

## Quick Start

```bash
cp env.sh.example .env.sh && source .env.sh
make fmt && make validate
cd vpc/examples/basic && terraform init && terraform plan
```

Composed examples:

```bash
# basic
cd examples/basic && cp terraform.tfvars.example terraform.tfvars
terraform init && terraform plan

# complete (enterprise)
cd examples/complete && cp terraform.tfvars.example terraform.tfvars
terraform init && terraform plan
```

Terragrunt stacks: [`terragrunt/basic`](./terragrunt/basic) · [`terragrunt/complete`](./terragrunt/complete)

## Terragrunt

See [`terragrunt/README.md`](./terragrunt/README.md). Remote state uses **COS** (`<project>-tfstate-<app_id>`).

## Repository Commands

```bash
make fmt
make validate
make docs
make list-modules
make ci
```

## Authentication

| Env | Purpose |
|-----|---------|
| `TENCENTCLOUD_SECRET_ID` | API SecretId |
| `TENCENTCLOUD_SECRET_KEY` | API SecretKey |
| `TENCENTCLOUD_SECURITY_TOKEN` | Optional STS |
| `TENCENTCLOUD_REGION` | Default region |
| `TENCENTCLOUD_APP_ID` | APPID (COS / Terragrunt) |

Copy [`env.sh.example`](./env.sh.example) → `.env.sh` (gitignored).

## Module Source

```hcl
module "vpc" {
  source = "git::https://github.com/hanyouqing/terraform-tencentcloud-modules.git//vpc?ref=v1.0.0"
  # ...
}
```

## License

Apache-2.0 — see [LICENSE](./LICENSE).
