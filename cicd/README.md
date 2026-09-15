# CI/CD

CODING / Git 流水线在腾讯云 Provider 中**不是**与 CVM 同级的一等资源。本目录提供企业落地模式；可编排部分见 TCR / TKE / CAM / KMS。

| 能力 | 推荐 | 模块 |
|------|------|------|
| 代码仓库 | GitHub / GitLab / CODING | 本目录 + `.github/workflows` |
| 镜像仓库 | TCR | [`../tcr`](../tcr) |
| 构建发布 | GitHub Actions / CODING CI | `examples/basic` / `examples/complete` |
| 运行时 | TKE / CVM | [`../tke`](../tke) [`../cvm`](../cvm) |
| 密钥 | CAM + KMS | [`../cam`](../cam) [`../kms`](../kms) |

## Examples

- [`examples/basic`](./examples/basic) — 校验 + 镜像推送骨架
- [`examples/complete`](./examples/complete) — 企业级：lint → build → TCR → TKE / Terragrunt deploy

## 推荐流水线

```text
Git push → CI (fmt/validate/test/build)
        → push image to TCR
        → deploy to TKE / terragrunt apply
```
