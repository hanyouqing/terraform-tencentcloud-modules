# AI / LLM Module Notes

腾讯云 **TI-ONE / 混元 / TokenHub** 目前 **没有** 与 CVM/VPC 同级的一等 Terraform 资源覆盖（训练任务、Notebook、Token 网关多为控制台 / API）。

企业 AI/LLM 落地推荐组合：

| 能力 | 推荐方案 | 本仓库模块 |
|------|----------|------------|
| 模型训练 / 微调 | TI-ONE 控制台或 API；GPU 资源可用 CVM/TKE | [`../cvm`](../cvm) [`../tke`](../tke) [`../cfs`](../cfs) |
| 推理服务 | TKE GPU + TCR 镜像；或 SCF 轻量推理 | [`../tke`](../tke) [`../tcr`](../tcr) [`../scf`](../scf) |
| 向量 / 检索 | Elasticsearch / 自建向量库 | [`../elasticsearch`](../elasticsearch) |
| 特征 / 数仓 | EMR / DLC / ClickHouse | [`../emr`](../emr) [`../dlc`](../dlc) [`../clickhouse`](../clickhouse) |
| 流式特征 | Oceanus + CKafka | [`../oceanus`](../oceanus) [`../ckafka`](../ckafka) |
| 密钥与权限 | CAM + KMS | [`../cam`](../cam) [`../kms`](../kms) |

## 推荐架构

```text
数据入湖 (COS/CFS) → EMR/DLC 特征
                   → Oceanus 实时特征
模型产物 → TCR
在线推理 → TKE GPU Deployment + CLB / API Gateway
可选网关 → 混元 / TokenHub（控制台开通）
观测 → CLS + APM + Monitor
```

## Examples

- [`examples/basic`](./examples/basic) — 文档化最小 LLM 推理依赖清单
- [`examples/complete`](./examples/complete) — 企业级 AI 数据+推理栈模块引用示意
