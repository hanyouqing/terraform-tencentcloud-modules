# Basic CI/CD pattern

Minimal GitHub Actions: Terraform fmt/validate + optional Docker build.

```yaml
# .github/workflows/ci-basic.yml
name: ci-basic
on: [push, pull_request]
jobs:
  terraform:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.14.2
      - run: terraform fmt -check -recursive
      - run: |
          for d in vpc mysql redis; do
            (cd $d && terraform init -backend=false && terraform validate)
          done
```

Secrets: none required for validate-only.
