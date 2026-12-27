# CKafka Module

Tencent Cloud CKafka instance + topics for enterprise messaging.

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
| [tencentcloud_ckafka_instance.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/ckafka_instance) | resource |
| [tencentcloud_ckafka_topic.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/ckafka_topic) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_band_width"></a> [band\_width](#input\_band\_width) | Bandwidth (MB/s) | `number` | `40` | no |
| <a name="input_config"></a> [config](#input\_config) | Instance config | <pre>object({<br/>    auto_create_topic_enable   = optional(bool, true)<br/>    default_num_partitions     = optional(number, 3)<br/>    default_replication_factor = optional(number, 3)<br/>  })</pre> | <pre>{<br/>  "auto_create_topic_enable": true,<br/>  "default_num_partitions": 3,<br/>  "default_replication_factor": 3<br/>}</pre> | no |
| <a name="input_disk_size"></a> [disk\_size](#input\_disk\_size) | Disk size GB | `number` | `200` | no |
| <a name="input_disk_type"></a> [disk\_type](#input\_disk\_type) | Disk type | `string` | `"CLOUD_BASIC"` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_instance_name"></a> [instance\_name](#input\_instance\_name) | CKafka instance name | `string` | n/a | yes |
| <a name="input_instance_type"></a> [instance\_type](#input\_instance\_type) | Instance type code | `number` | `1` | no |
| <a name="input_kafka_version"></a> [kafka\_version](#input\_kafka\_version) | Kafka version | `string` | `"2.8.1"` | no |
| <a name="input_msg_retention_time"></a> [msg\_retention\_time](#input\_msg\_retention\_time) | Message retention minutes | `number` | `1440` | no |
| <a name="input_multi_zone_flag"></a> [multi\_zone\_flag](#input\_multi\_zone\_flag) | Enable multi-AZ | `bool` | `false` | no |
| <a name="input_partition"></a> [partition](#input\_partition) | Max partitions | `number` | `400` | no |
| <a name="input_period"></a> [period](#input\_period) | Prepaid period months (when applicable) | `number` | `1` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_renew_flag"></a> [renew\_flag](#input\_renew\_flag) | Renew flag | `number` | `0` | no |
| <a name="input_specifications_type"></a> [specifications\_type](#input\_specifications\_type) | profession or premium | `string` | `"profession"` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet ID | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |
| <a name="input_topics"></a> [topics](#input\_topics) | Map of topics to create | <pre>map(object({<br/>    partition_num        = optional(number, 3)<br/>    replica_num          = optional(number, 2)<br/>    note                 = optional(string, null)<br/>    enable_white_list    = optional(bool, false)<br/>    ip_white_list        = optional(list(string), [])<br/>    clean_up_policy      = optional(string, "delete")<br/>    sync_replica_min_num = optional(number, null)<br/>    retention            = optional(number, null)<br/>  }))</pre> | `{}` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID | `string` | n/a | yes |
| <a name="input_zone_id"></a> [zone\_id](#input\_zone\_id) | Primary zone ID (numeric) | `number` | n/a | yes |
| <a name="input_zone_ids"></a> [zone\_ids](#input\_zone\_ids) | Zone IDs when multi\_zone\_flag is true | `list(number)` | `[]` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_instance_id"></a> [instance\_id](#output\_instance\_id) | CKafka instance ID |
| <a name="output_topic_ids"></a> [topic\_ids](#output\_topic\_ids) | Map of topic names to IDs |
<!-- END_TF_DOCS -->
