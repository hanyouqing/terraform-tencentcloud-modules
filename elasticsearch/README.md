# Elasticsearch Module

Tencent Cloud ES (search / logging analytics) with ACL and COS backup options.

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
| [tencentcloud_elasticsearch_instance.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/elasticsearch_instance) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_acl_white_list"></a> [acl\_white\_list](#input\_acl\_white\_list) | ES ACL white list | `list(string)` | `[]` | no |
| <a name="input_availability_zone"></a> [availability\_zone](#input\_availability\_zone) | Availability zone | `string` | n/a | yes |
| <a name="input_basic_security_type"></a> [basic\_security\_type](#input\_basic\_security\_type) | 1 disable / 2 enable X-Pack auth (basic license) | `number` | `2` | no |
| <a name="input_charge_type"></a> [charge\_type](#input\_charge\_type) | POSTPAID\_BY\_HOUR or PREPAID | `string` | `"POSTPAID_BY_HOUR"` | no |
| <a name="input_cos_backup"></a> [cos\_backup](#input\_cos\_backup) | Optional COS auto backup | <pre>object({<br/>    is_auto_backup = bool<br/>    backup_time    = string<br/>  })</pre> | `null` | no |
| <a name="input_elasticsearch_version"></a> [elasticsearch\_version](#input\_elasticsearch\_version) | Elasticsearch version | `string` | `"7.10.1"` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_instance_name"></a> [instance\_name](#input\_instance\_name) | ES instance name | `string` | n/a | yes |
| <a name="input_license_type"></a> [license\_type](#input\_license\_type) | oss / basic / platinum | `string` | `"basic"` | no |
| <a name="input_node_info_list"></a> [node\_info\_list](#input\_node\_info\_list) | ES node groups | <pre>list(object({<br/>    node_num  = number<br/>    node_type = string<br/>    type      = optional(string, "hotData")<br/>    disk_size = optional(number)<br/>    disk_type = optional(string)<br/>    encrypt   = optional(bool, false)<br/>  }))</pre> | <pre>[<br/>  {<br/>    "encrypt": false,<br/>    "node_num": 2,<br/>    "node_type": "ES.S1.MEDIUM8",<br/>    "type": "hotData"<br/>  }<br/>]</pre> | no |
| <a name="input_password"></a> [password](#input\_password) | ES password | `string` | n/a | yes |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet ID | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID | `string` | n/a | yes |
| <a name="input_web_node"></a> [web\_node](#input\_web\_node) | Optional Kibana/web node | <pre>object({<br/>    node_num  = number<br/>    node_type = string<br/>  })</pre> | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_elasticsearch_port"></a> [elasticsearch\_port](#output\_elasticsearch\_port) | ES port |
| <a name="output_elasticsearch_vip"></a> [elasticsearch\_vip](#output\_elasticsearch\_vip) | ES VIP |
| <a name="output_instance_id"></a> [instance\_id](#output\_instance\_id) | ES instance ID |
| <a name="output_kibana_url"></a> [kibana\_url](#output\_kibana\_url) | Kibana URL |
<!-- END_TF_DOCS -->
