# VPC Module

Enterprise VPC for Tencent Cloud with public/private subnets, custom route tables, and optional NAT gateway.

## Features

- VPC with DNS servers and optional assistant CIDRs
- Public and private subnet maps with dedicated route tables
- Optional NAT gateway (standard/traditional) with EIP allocation
- Default private-subnet route `0.0.0.0/0 → NAT` when NAT is enabled
- Consistent tagging (`ManagedBy`, `Module`, `Project`, `Environment`)

## Usage

```hcl
module "vpc" {
  source = "git::https://github.com/hanyouqing/terraform-tencentcloud-modules.git//vpc?ref=v1.0.0"

  vpc_name   = "prod-vpc"
  cidr_block = "10.0.0.0/16"

  public_subnets = {
    public-a = {
      name              = "public-a"
      cidr_block        = "10.0.0.0/24"
      availability_zone = "ap-guangzhou-3"
    }
  }

  private_subnets = {
    private-a = {
      name              = "private-a"
      cidr_block        = "10.0.10.0/24"
      availability_zone = "ap-guangzhou-3"
    }
  }

  create_nat_gateway = true
  project            = "demo"
  environment        = "production"
}
```

<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
