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
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.14.2 |
| <a name="requirement_tencentcloud"></a> [tencentcloud](#requirement\_tencentcloud) | ~> 1.83 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_tencentcloud"></a> [tencentcloud](#provider\_tencentcloud) | 1.83.31 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [tencentcloud_eip.nat](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/eip) | resource |
| [tencentcloud_nat_gateway.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/nat_gateway) | resource |
| [tencentcloud_route_table.private](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/route_table) | resource |
| [tencentcloud_route_table.public](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/route_table) | resource |
| [tencentcloud_route_table_entry.private_default_nat](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/route_table_entry) | resource |
| [tencentcloud_subnet.private](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/subnet) | resource |
| [tencentcloud_subnet.public](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/subnet) | resource |
| [tencentcloud_vpc.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/vpc) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_assistant_cidrs"></a> [assistant\_cidrs](#input\_assistant\_cidrs) | Assistant CIDR blocks for the VPC | `set(string)` | `[]` | no |
| <a name="input_cidr_block"></a> [cidr\_block](#input\_cidr\_block) | Primary CIDR block for the VPC | `string` | `"10.0.0.0/16"` | no |
| <a name="input_create_nat_gateway"></a> [create\_nat\_gateway](#input\_create\_nat\_gateway) | Create a NAT gateway and EIPs for private subnet egress | `bool` | `false` | no |
| <a name="input_dns_servers"></a> [dns\_servers](#input\_dns\_servers) | DNS servers for the VPC (0-5 entries) | `list(string)` | <pre>[<br/>  "183.60.83.19",<br/>  "183.60.82.98"<br/>]</pre> | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_is_multicast"></a> [is\_multicast](#input\_is\_multicast) | Enable VPC multicast (whitelist restricted; keep false unless required) | `bool` | `false` | no |
| <a name="input_nat_bandwidth"></a> [nat\_bandwidth](#input\_nat\_bandwidth) | Traditional NAT max public bandwidth (Mbps). Ignored for standard NAT. | `number` | `100` | no |
| <a name="input_nat_eip_count"></a> [nat\_eip\_count](#input\_nat\_eip\_count) | Number of EIPs to allocate and bind to the NAT gateway | `number` | `1` | no |
| <a name="input_nat_gateway_name"></a> [nat\_gateway\_name](#input\_nat\_gateway\_name) | Name of the NAT gateway | `string` | `"nat-gateway"` | no |
| <a name="input_nat_max_concurrent"></a> [nat\_max\_concurrent](#input\_nat\_max\_concurrent) | Traditional NAT max concurrent connections. Ignored for standard NAT. | `number` | `1000000` | no |
| <a name="input_nat_product_version"></a> [nat\_product\_version](#input\_nat\_product\_version) | NAT product version: 1 = traditional, 2 = standard | `number` | `2` | no |
| <a name="input_nat_subnet_key"></a> [nat\_subnet\_key](#input\_nat\_subnet\_key) | Optional private subnet key used as NAT subnet\_id. Empty skips subnet binding. | `string` | `""` | no |
| <a name="input_private_subnets"></a> [private\_subnets](#input\_private\_subnets) | Map of private subnets (optionally route via NAT gateway) | <pre>map(object({<br/>    name              = string<br/>    cidr_block        = string<br/>    availability_zone = string<br/>    is_multicast      = optional(bool, false)<br/>  }))</pre> | `{}` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_public_subnets"></a> [public\_subnets](#input\_public\_subnets) | Map of public subnets (route to EIP / Internet via default route) | <pre>map(object({<br/>    name              = string<br/>    cidr_block        = string<br/>    availability_zone = string<br/>    is_multicast      = optional(bool, false)<br/>  }))</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |
| <a name="input_vpc_name"></a> [vpc\_name](#input\_vpc\_name) | Name of the VPC | `string` | `"vpc"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_default_route_table_id"></a> [default\_route\_table\_id](#output\_default\_route\_table\_id) | Default route table ID created with the VPC |
| <a name="output_nat_eip_public_ips"></a> [nat\_eip\_public\_ips](#output\_nat\_eip\_public\_ips) | Public IPs bound to the NAT gateway |
| <a name="output_nat_gateway_id"></a> [nat\_gateway\_id](#output\_nat\_gateway\_id) | ID of the NAT gateway |
| <a name="output_private_route_table_ids"></a> [private\_route\_table\_ids](#output\_private\_route\_table\_ids) | Map of private route table IDs |
| <a name="output_private_subnet_cidrs"></a> [private\_subnet\_cidrs](#output\_private\_subnet\_cidrs) | Map of private subnet CIDR blocks |
| <a name="output_private_subnet_ids"></a> [private\_subnet\_ids](#output\_private\_subnet\_ids) | Map of private subnet IDs |
| <a name="output_public_route_table_ids"></a> [public\_route\_table\_ids](#output\_public\_route\_table\_ids) | Map of public route table IDs |
| <a name="output_public_subnet_cidrs"></a> [public\_subnet\_cidrs](#output\_public\_subnet\_cidrs) | Map of public subnet CIDR blocks |
| <a name="output_public_subnet_ids"></a> [public\_subnet\_ids](#output\_public\_subnet\_ids) | Map of public subnet IDs |
| <a name="output_vpc_cidr_block"></a> [vpc\_cidr\_block](#output\_vpc\_cidr\_block) | CIDR block of the VPC |
| <a name="output_vpc_id"></a> [vpc\_id](#output\_vpc\_id) | ID of the VPC |
| <a name="output_vpc_name"></a> [vpc\_name](#output\_vpc\_name) | Name of the VPC |
<!-- END_TF_DOCS -->
