# Complete CI/CD pattern (enterprise)

```text
lint → unit validate → docker build → push TCR → terragrunt apply (prod)
```

```yaml
# .github/workflows/deploy-complete.yml (示意)
name: deploy-complete
on:
  push:
    branches: [main]
jobs:
  validate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
      - run: make fmt-check validate-modules
  build-push:
    needs: validate
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Login TCR & push
        env:
          TCR_USER: ${{ secrets.TCR_USER }}
          TCR_PASS: ${{ secrets.TCR_PASS }}
          TCR_DOMAIN: ${{ secrets.TCR_DOMAIN }}
        run: |
          echo "$TCR_PASS" | docker login "$TCR_DOMAIN" -u "$TCR_USER" --password-stdin
          docker build -t "$TCR_DOMAIN/app/api:${GITHUB_SHA}" .
          docker push "$TCR_DOMAIN/app/api:${GITHUB_SHA}"
  deploy:
    needs: build-push
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/checkout@v4
      - name: Terragrunt apply complete stack
        env:
          TENCENTCLOUD_SECRET_ID: ${{ secrets.TENCENTCLOUD_SECRET_ID }}
          TENCENTCLOUD_SECRET_KEY: ${{ secrets.TENCENTCLOUD_SECRET_KEY }}
          TENCENTCLOUD_APP_ID: ${{ secrets.TENCENTCLOUD_APP_ID }}
          MYSQL_ROOT_PASSWORD: ${{ secrets.MYSQL_ROOT_PASSWORD }}
          PG_ROOT_PASSWORD: ${{ secrets.PG_ROOT_PASSWORD }}
          REDIS_PASSWORD: ${{ secrets.REDIS_PASSWORD }}
          ES_PASSWORD: ${{ secrets.ES_PASSWORD }}
        run: |
          cd terragrunt/complete/ap-guangzhou/prod
          terragrunt run-all plan
          # terragrunt run-all apply -auto-approve
```

Wire TCR namespaces via [`../../tcr`](../../tcr) and runtime via [`../../tke`](../../tke).
