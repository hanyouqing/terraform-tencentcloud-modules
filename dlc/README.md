# DLC Module

Tencent Cloud Data Lake Compute (Spark / Presto virtual engines).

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
| [tencentcloud_dlc_data_engine.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/dlc_data_engine) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_auto_resume"></a> [auto\_resume](#input\_auto\_resume) | Auto resume | `bool` | `false` | no |
| <a name="input_cidr_block"></a> [cidr\_block](#input\_cidr\_block) | Engine CIDR | `string` | `"10.255.0.0/16"` | no |
| <a name="input_cluster_type"></a> [cluster\_type](#input\_cluster\_type) | spark\_cu / spark\_private / presto\_cu / presto\_private | `string` | `"spark_cu"` | no |
| <a name="input_data_engine_name"></a> [data\_engine\_name](#input\_data\_engine\_name) | Virtual cluster / engine name | `string` | n/a | yes |
| <a name="input_engine_exec_type"></a> [engine\_exec\_type](#input\_engine\_exec\_type) | BATCH or SQL | `string` | `"BATCH"` | no |
| <a name="input_engine_generation"></a> [engine\_generation](#input\_engine\_generation) | Native or SuperSQL | `string` | `"Native"` | no |
| <a name="input_engine_type"></a> [engine\_type](#input\_engine\_type) | spark or presto | `string` | `"spark"` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_image_version_name"></a> [image\_version\_name](#input\_image\_version\_name) | Image version name | `string` | `"Standard-S 1.1"` | no |
| <a name="input_max_clusters"></a> [max\_clusters](#input\_max\_clusters) | Max clusters | `number` | `1` | no |
| <a name="input_message"></a> [message](#input\_message) | Description | `string` | `"Managed by Terraform"` | no |
| <a name="input_min_clusters"></a> [min\_clusters](#input\_min\_clusters) | Min clusters | `number` | `1` | no |
| <a name="input_mode"></a> [mode](#input\_mode) | Engine mode | `number` | `1` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_session_resource_template"></a> [session\_resource\_template](#input\_session\_resource\_template) | Spark session template | <pre>object({<br/>    driver_size          = optional(string, "medium")<br/>    executor_size        = optional(string, "medium")<br/>    executor_nums        = optional(number, 1)<br/>    executor_max_numbers = optional(number, 7)<br/>  })</pre> | <pre>{<br/>  "driver_size": "medium",<br/>  "executor_max_numbers": 7,<br/>  "executor_nums": 1,<br/>  "executor_size": "medium"<br/>}</pre> | no |
| <a name="input_size"></a> [size](#input\_size) | CU size | `number` | `16` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_data_engine_id"></a> [data\_engine\_id](#output\_data\_engine\_id) | DLC data engine ID |
| <a name="output_id"></a> [id](#output\_id) | Resource ID |
<!-- END_TF_DOCS -->
