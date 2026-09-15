# GEMINI.md - Project Guidelines & Standards

This document defines the standards, conventions, and workflows for the `terraform-tencentcloud-modules` project. All changes and new modules must adhere to these guidelines.

## 1. Project Objective

Create a suite of **production-ready**, **secure**, and **cost-aware** Terraform modules for Tencent Cloud (腾讯云).

- **Production-Ready**: High availability, security hardening, monitoring hooks, and robust validation.
- **Terragrunt Friendly**: Clean inputs/outputs; **no provider or backend blocks inside modules**.
- **Enterprise Defaults**: Private-by-default networking, encrypted storage, least-privilege security groups.

## 2. Module Structure

```text
module-name/
├── main.tf             # Core resource definitions
├── variables.tf        # Input variables (types + descriptions + validation)
├── outputs.tf          # Outputs (with descriptions)
├── versions.tf         # Terraform & provider constraints
├── data.tf             # Data sources (optional)
├── README.md           # Docs (terraform-docs inject)
└── examples/
    ├── basic/          # Minimal secure setup
    └── complete/       # Production-grade feature set
```

## 3. Coding Standards

### Naming
- Resources/data: `snake_case` (prefer `this` or a specific name for the primary resource).
- Variables/outputs: `snake_case`.
- Tags: always merge module defaults with user `tags`.

### Variables
- Always set `type` and `description`.
- Avoid `any`; prefer `object({...})` / `map(object({...}))`.
- Security-sensitive inputs (open CIDRs, passwords) must **not** have insecure defaults.
- Use `validation {}` for CIDRs, enums, and length constraints.

### Outputs
- Expose IDs and attributes needed by dependent modules.
- Mark secrets with `sensitive = true`.

### Tagging

```hcl
tags = merge(
  {
    ManagedBy   = "terraform"
    Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/<module-name>"
    Project     = var.project
    Environment = var.environment
  },
  var.tags
)
```

## 4. Security Guidelines

- Default security group ingress is empty / locked down.
- Prefer private subnets + NAT for outbound; avoid public CVM unless required.
- Enable COS versioning and encryption for production buckets.
- Never commit secrets; use variables without defaults or SSM/KMS.
- Modules must be Checkov/tfsec friendly; suppress only with justification.

## 5. Versioning

- **Terraform**: `>= 1.14.2`
- **Provider**: `tencentcloudstack/tencentcloud` `~> 1.83`

## 6. Implementation Workflow

1. Analyze the Tencent Cloud resource and HA/security constraints.
2. Scaffold module structure.
3. Implement `main.tf` / `variables.tf` / `outputs.tf` / `versions.tf`.
4. Add `examples/basic` and `examples/complete`.
5. `terraform fmt` + `terraform validate`.
6. Generate README with terraform-docs.

---
**Note**: When security conflicts with convenience in a basic example, prioritize security (e.g. require caller IP for SSH instead of `0.0.0.0/0`).
