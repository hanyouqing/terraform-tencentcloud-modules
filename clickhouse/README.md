# ClickHouse Module

Tencent Cloud TCHouse-C / ClickHouse (CDWCH) analytic warehouse.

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
| [tencentcloud_clickhouse_instance.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/clickhouse_instance) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_charge_type"></a> [charge\_type](#input\_charge\_type) | POSTPAID\_BY\_HOUR or PREPAID | `string` | `"POSTPAID_BY_HOUR"` | no |
| <a name="input_ck_default_user_pwd"></a> [ck\_default\_user\_pwd](#input\_ck\_default\_user\_pwd) | Default user password | `string` | `null` | no |
| <a name="input_common_spec"></a> [common\_spec](#input\_common\_spec) | ZK / common node specification (count must be 3 when set). Null to omit. | <pre>object({<br/>    spec_name = string<br/>    count     = number<br/>    disk_size = number<br/>  })</pre> | `null` | no |
| <a name="input_data_spec"></a> [data\_spec](#input\_data\_spec) | Data node specification | <pre>object({<br/>    spec_name = string<br/>    count     = number<br/>    disk_size = number<br/>  })</pre> | <pre>{<br/>  "count": 2,<br/>  "disk_size": 300,<br/>  "spec_name": "SCH6"<br/>}</pre> | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_ha_flag"></a> [ha\_flag](#input\_ha\_flag) | High availability | `bool` | `true` | no |
| <a name="input_instance_name"></a> [instance\_name](#input\_instance\_name) | ClickHouse instance name | `string` | n/a | yes |
| <a name="input_product_version"></a> [product\_version](#input\_product\_version) | ClickHouse product version | `string` | `"21.8.12.29"` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_renew_flag"></a> [renew\_flag](#input\_renew\_flag) | PREPAID renew flag | `number` | `null` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet ID | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |
| <a name="input_time_span"></a> [time\_span](#input\_time\_span) | PREPAID time span (months) | `number` | `null` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID | `string` | n/a | yes |
| <a name="input_zone"></a> [zone](#input\_zone) | Availability zone | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_instance_id"></a> [instance\_id](#output\_instance\_id) | ClickHouse instance ID |
<!-- END_TF_DOCS -->
