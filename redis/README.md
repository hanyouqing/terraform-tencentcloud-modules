# Redis Module

TencentDB for Redis (memory edition) with VPC-only access.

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
| [tencentcloud_redis_instance.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/redis_instance) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_availability_zone"></a> [availability\_zone](#input\_availability\_zone) | Availability zone | `string` | n/a | yes |
| <a name="input_charge_type"></a> [charge\_type](#input\_charge\_type) | POSTPAID or PREPAID | `string` | `"POSTPAID"` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_mem_size"></a> [mem\_size](#input\_mem\_size) | Memory size in MB | `number` | `1024` | no |
| <a name="input_name"></a> [name](#input\_name) | Redis instance name | `string` | n/a | yes |
| <a name="input_password"></a> [password](#input\_password) | Redis password (8-16 chars) | `string` | n/a | yes |
| <a name="input_port"></a> [port](#input\_port) | Redis port | `number` | `6379` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_redis_replicas_num"></a> [redis\_replicas\_num](#input\_redis\_replicas\_num) | Replica count | `number` | `1` | no |
| <a name="input_redis_shard_num"></a> [redis\_shard\_num](#input\_redis\_shard\_num) | Shard count (cluster editions) | `number` | `1` | no |
| <a name="input_replica_zone_ids"></a> [replica\_zone\_ids](#input\_replica\_zone\_ids) | Replica zone IDs for multi-AZ | `list(number)` | `[]` | no |
| <a name="input_replicas_read_only"></a> [replicas\_read\_only](#input\_replicas\_read\_only) | Enable replica read-only | `bool` | `false` | no |
| <a name="input_security_groups"></a> [security\_groups](#input\_security\_groups) | Security group IDs | `list(string)` | `[]` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet ID | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |
| <a name="input_type_id"></a> [type\_id](#input\_type\_id) | Redis type ID (e.g. 15 = Redis 6.2 standard, 16 = cluster) | `number` | `15` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_instance_id"></a> [instance\_id](#output\_instance\_id) | Redis instance ID |
| <a name="output_ip"></a> [ip](#output\_ip) | Redis private IP |
| <a name="output_port"></a> [port](#output\_port) | Redis port |
| <a name="output_status"></a> [status](#output\_status) | Instance status |
<!-- END_TF_DOCS -->
