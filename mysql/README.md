# MySQL Module

TencentDB for MySQL with multi-AZ defaults, destroy protection, and private-only access.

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
| [tencentcloud_mysql_instance.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/mysql_instance) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_availability_zone"></a> [availability\_zone](#input\_availability\_zone) | Primary availability zone | `string` | n/a | yes |
| <a name="input_charge_type"></a> [charge\_type](#input\_charge\_type) | POSTPAID or PREPAID | `string` | `"POSTPAID"` | no |
| <a name="input_cpu"></a> [cpu](#input\_cpu) | CPU cores (optional) | `number` | `null` | no |
| <a name="input_destroy_protect"></a> [destroy\_protect](#input\_destroy\_protect) | on or off | `string` | `"on"` | no |
| <a name="input_device_type"></a> [device\_type](#input\_device\_type) | UNIVERSAL, EXCLUSIVE, BASIC\_V2, CLOUD\_NATIVE\_CLUSTER, ... | `string` | `"UNIVERSAL"` | no |
| <a name="input_engine_version"></a> [engine\_version](#input\_engine\_version) | MySQL engine version | `string` | `"8.0"` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_first_slave_zone"></a> [first\_slave\_zone](#input\_first\_slave\_zone) | First slave AZ for multi-AZ (slave\_deploy\_mode = 1) | `string` | `null` | no |
| <a name="input_instance_name"></a> [instance\_name](#input\_instance\_name) | MySQL instance name | `string` | n/a | yes |
| <a name="input_internet_service"></a> [internet\_service](#input\_internet\_service) | Enable public network: 0 = No, 1 = Yes (prefer 0) | `number` | `0` | no |
| <a name="input_intranet_port"></a> [intranet\_port](#input\_intranet\_port) | Intranet port | `number` | `3306` | no |
| <a name="input_mem_size"></a> [mem\_size](#input\_mem\_size) | Memory size in MB | `number` | `4000` | no |
| <a name="input_parameters"></a> [parameters](#input\_parameters) | MySQL parameters | `map(string)` | <pre>{<br/>  "character_set_server": "utf8mb4",<br/>  "max_connections": "1000"<br/>}</pre> | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_root_password"></a> [root\_password](#input\_root\_password) | Root password | `string` | n/a | yes |
| <a name="input_security_groups"></a> [security\_groups](#input\_security\_groups) | Security group IDs | `list(string)` | `[]` | no |
| <a name="input_slave_deploy_mode"></a> [slave\_deploy\_mode](#input\_slave\_deploy\_mode) | 0 = single AZ, 1 = multi AZ | `number` | `1` | no |
| <a name="input_slave_sync_mode"></a> [slave\_sync\_mode](#input\_slave\_sync\_mode) | 0 = async, 1 = semi-sync, 2 = strong sync | `number` | `1` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet ID | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |
| <a name="input_volume_size"></a> [volume\_size](#input\_volume\_size) | Disk size in GB | `number` | `200` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_instance_id"></a> [instance\_id](#output\_instance\_id) | MySQL instance ID |
| <a name="output_intranet_ip"></a> [intranet\_ip](#output\_intranet\_ip) | Intranet IP |
| <a name="output_intranet_port"></a> [intranet\_port](#output\_intranet\_port) | Intranet port |
<!-- END_TF_DOCS -->
