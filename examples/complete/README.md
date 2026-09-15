# Complete enterprise composed example

Production-oriented stack: multi-AZ VPC+NAT, MySQL, PostgreSQL, Redis, Elasticsearch,
CKafka, APM, CLS, Monitor, KMS, COS, CAM.

```bash
cp terraform.tfvars.example terraform.tfvars
# fill passwords / zone IDs / app_id
terraform init && terraform plan
```

Multi-account organization lives in [`../landing-zone`](../landing-zone) (management account).
Minimal smoke stack: [`../basic`](../basic).
