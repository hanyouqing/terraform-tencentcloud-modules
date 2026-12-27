# CCN Module

Cloud Connect Network (高速通道) instance and VPC/DC attachments.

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
| [tencentcloud_ccn.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/ccn) | resource |
| [tencentcloud_ccn_attachment_v2.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/ccn_attachment_v2) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_attachments"></a> [attachments](#input\_attachments) | Map of CCN attachments (VPC / DIRECTCONNECT / BMVPC / VPNGW) | <pre>map(object({<br/>    instance_id     = string<br/>    instance_type   = string<br/>    instance_region = string<br/>    description     = optional(string, null)<br/>    ccn_uin         = optional(string, null)<br/>    route_table_id  = optional(string, null)<br/>  }))</pre> | `{}` | no |
| <a name="input_bandwidth_limit_type"></a> [bandwidth\_limit\_type](#input\_bandwidth\_limit\_type) | INTER\_REGION\_LIMIT or OUTER\_REGION\_LIMIT | `string` | `"INTER_REGION_LIMIT"` | no |
| <a name="input_charge_type"></a> [charge\_type](#input\_charge\_type) | PREPAID or POSTPAID | `string` | `"POSTPAID"` | no |
| <a name="input_description"></a> [description](#input\_description) | CCN description | `string` | `"Managed by Terraform"` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_name"></a> [name](#input\_name) | CCN name | `string` | n/a | yes |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_qos"></a> [qos](#input\_qos) | PT / AU / AG | `string` | `"AG"` | no |
| <a name="input_route_ecmp_flag"></a> [route\_ecmp\_flag](#input\_route\_ecmp\_flag) | Enable ECMP routes | `bool` | `false` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_attachment_ids"></a> [attachment\_ids](#output\_attachment\_ids) | Map of attachment IDs |
| <a name="output_ccn_id"></a> [ccn\_id](#output\_ccn\_id) | CCN ID |
| <a name="output_state"></a> [state](#output\_state) | CCN state |
<!-- END_TF_DOCS -->
