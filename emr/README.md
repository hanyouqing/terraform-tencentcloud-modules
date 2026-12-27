# EMR Module

Tencent Cloud Elastic MapReduce clusters (Hadoop / Spark big-data runtime).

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
| [tencentcloud_emr_cluster.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/emr_cluster) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_availability_zone"></a> [availability\_zone](#input\_availability\_zone) | Placement zone | `string` | n/a | yes |
| <a name="input_core_count"></a> [core\_count](#input\_core\_count) | Core node count | `number` | `2` | no |
| <a name="input_display_strategy"></a> [display\_strategy](#input\_display\_strategy) | Console display strategy | `string` | `"clusterList"` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_instance_name"></a> [instance\_name](#input\_instance\_name) | EMR cluster name | `string` | n/a | yes |
| <a name="input_master_count"></a> [master\_count](#input\_master\_count) | Master node count | `number` | `1` | no |
| <a name="input_node_spec"></a> [node\_spec](#input\_node\_spec) | Shared master/core resource spec | <pre>object({<br/>    mem_size     = optional(number, 8192)<br/>    cpu          = optional(number, 4)<br/>    disk_size    = optional(number, 100)<br/>    disk_type    = optional(string, "CLOUD_PREMIUM")<br/>    spec         = string<br/>    storage_type = optional(number, 5)<br/>    root_size    = optional(number, 50)<br/>  })</pre> | n/a | yes |
| <a name="input_password"></a> [password](#input\_password) | Cluster login password | `string` | n/a | yes |
| <a name="input_pay_mode"></a> [pay\_mode](#input\_pay\_mode) | 0 = postpaid, 1 = prepaid | `number` | `0` | no |
| <a name="input_product_id"></a> [product\_id](#input\_product\_id) | EMR product ID (see Tencent docs; e.g. 4 = Hadoop) | `number` | `4` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Tencent Cloud project ID | `number` | `0` | no |
| <a name="input_security_group_id"></a> [security\_group\_id](#input\_security\_group\_id) | Security group ID | `string` | n/a | yes |
| <a name="input_softwares"></a> [softwares](#input\_softwares) | Software components | `list(string)` | <pre>[<br/>  "zookeeper-3.6.1",<br/>  "hadoop-3.2.2",<br/>  "spark-3.2.2"<br/>]</pre> | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet ID | `string` | n/a | yes |
| <a name="input_support_ha"></a> [support\_ha](#input\_support\_ha) | 0 = no HA, 1 = HA | `number` | `0` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |
| <a name="input_time_span"></a> [time\_span](#input\_time\_span) | Billing time span | `number` | `3600` | no |
| <a name="input_time_unit"></a> [time\_unit](#input\_time\_unit) | Billing time unit | `string` | `"s"` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_cluster_id"></a> [cluster\_id](#output\_cluster\_id) | EMR cluster ID |
<!-- END_TF_DOCS -->
