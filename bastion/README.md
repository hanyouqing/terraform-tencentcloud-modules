# Bastion Module

Tencent Cloud Bastion Host / DASB (堡垒机) SaaS resource.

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
| [tencentcloud_dasb_resource.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/dasb_resource) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_auto_renew_flag"></a> [auto\_renew\_flag](#input\_auto\_renew\_flag) | 1 = auto renew, 0 = not | `number` | `1` | no |
| <a name="input_cidr_block"></a> [cidr\_block](#input\_cidr\_block) | Subnet CIDR that requires service activation | `string` | n/a | yes |
| <a name="input_deploy_region"></a> [deploy\_region](#input\_deploy\_region) | Deploy region | `string` | n/a | yes |
| <a name="input_deploy_zone"></a> [deploy\_zone](#input\_deploy\_zone) | Deploy availability zone | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_package_bandwidth"></a> [package\_bandwidth](#input\_package\_bandwidth) | Bandwidth expansion packets (integer multiple of 4) | `number` | `0` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_resource_edition"></a> [resource\_edition](#input\_resource\_edition) | standard or pro | `string` | `"standard"` | no |
| <a name="input_resource_node"></a> [resource\_node](#input\_resource\_node) | Number of resource nodes | `number` | `50` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet ID | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |
| <a name="input_time_span"></a> [time\_span](#input\_time\_span) | Billing duration (months) | `number` | `1` | no |
| <a name="input_time_unit"></a> [time\_unit](#input\_time\_unit) | Billing unit (only m supported) | `string` | `"m"` | no |
| <a name="input_vpc_cidr_block"></a> [vpc\_cidr\_block](#input\_vpc\_cidr\_block) | VPC CIDR that requires service activation | `string` | n/a | yes |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_resource_id"></a> [resource\_id](#output\_resource\_id) | Bastion / DASB resource ID |
<!-- END_TF_DOCS -->
