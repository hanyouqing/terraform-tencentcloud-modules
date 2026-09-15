# Basic AI / LLM pattern

Minimal dependencies for an LLM inference demo:

1. VPC + Security Group
2. TCR (model/runtime image)
3. TKE GPU node pool (or CVM with GPU)
4. CLS + APM for observability

Use modules: `vpc`, `security-group`, `tcr`, `tke`, `cls`, `apm`.
TI-ONE / Hunyuan API keys stay in Secrets Manager (`kms`) or CI secrets.
