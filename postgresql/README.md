# PostgreSQL Module

TencentDB for PostgreSQL (RDS family) with private networking defaults.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.14.2 |
| <a name="requirement_tencentcloud"></a> [tencentcloud](#requirement\_tencentcloud) | ~> 1.83 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_tencentcloud"></a> [tencentcloud](#provider\_tencentcloud) | ~> 1.83 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [tencentcloud_postgresql_instance.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/postgresql_instance) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_availability_zone"></a> [availability\_zone](#input\_availability\_zone) | Availability zone | `string` | n/a | yes |
| <a name="input_charge_type"></a> [charge\_type](#input\_charge\_type) | POSTPAID\_BY\_HOUR or PREPAID | `string` | `"POSTPAID_BY_HOUR"` | no |
| <a name="input_charset"></a> [charset](#input\_charset) | Character set | `string` | `"UTF8"` | no |
| <a name="input_cpu"></a> [cpu](#input\_cpu) | CPU cores | `number` | `2` | no |
| <a name="input_db_major_version"></a> [db\_major\_version](#input\_db\_major\_version) | Major version: 10-16 | `string` | `"15"` | no |
| <a name="input_engine_version"></a> [engine\_version](#input\_engine\_version) | Engine version e.g. 15.1 | `string` | `"15.1"` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_memory"></a> [memory](#input\_memory) | Memory in GB | `number` | `4` | no |
| <a name="input_name"></a> [name](#input\_name) | PostgreSQL instance name | `string` | n/a | yes |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Tencent Cloud project ID | `number` | `0` | no |
| <a name="input_root_password"></a> [root\_password](#input\_root\_password) | Root password | `string` | n/a | yes |
| <a name="input_root_user"></a> [root\_user](#input\_root\_user) | Root username | `string` | `"root123"` | no |
| <a name="input_security_groups"></a> [security\_groups](#input\_security\_groups) | Security group IDs | `list(string)` | `[]` | no |
| <a name="input_storage"></a> [storage](#input\_storage) | Storage in GB | `number` | `100` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet ID | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_instance_id"></a> [instance\_id](#output\_instance\_id) | PostgreSQL instance ID |
| <a name="output_private_access_ip"></a> [private\_access\_ip](#output\_private\_access\_ip) | Private IP |
| <a name="output_private_access_port"></a> [private\_access\_port](#output\_private\_access\_port) | Private port |
<!-- END_TF_DOCS -->
