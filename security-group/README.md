# Security Group Module

Production security group with ordered rule sets. Ingress defaults to locked-down (empty).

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
| [tencentcloud_security_group.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/security_group) | resource |
| [tencentcloud_security_group_rule_set.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/security_group_rule_set) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_description"></a> [description](#input\_description) | Description of the security group | `string` | `"Managed by Terraform"` | no |
| <a name="input_egress_rules"></a> [egress\_rules](#input\_egress\_rules) | Ordered egress rules. Default allows all outbound. | <pre>list(object({<br/>    action             = string<br/>    protocol           = optional(string, "ALL")<br/>    port               = optional(string, "ALL")<br/>    cidr_block         = optional(string, null)<br/>    ipv6_cidr_block    = optional(string, null)<br/>    source_security_id = optional(string, null)<br/>    description        = optional(string, "")<br/>  }))</pre> | <pre>[<br/>  {<br/>    "action": "ACCEPT",<br/>    "cidr_block": "0.0.0.0/0",<br/>    "description": "Allow all outbound",<br/>    "port": "ALL",<br/>    "protocol": "ALL"<br/>  }<br/>]</pre> | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_ingress_rules"></a> [ingress\_rules](#input\_ingress\_rules) | Ordered ingress rules. Default empty (locked down). | <pre>list(object({<br/>    action             = string<br/>    protocol           = optional(string, "TCP")<br/>    port               = optional(string, "ALL")<br/>    cidr_block         = optional(string, null)<br/>    ipv6_cidr_block    = optional(string, null)<br/>    source_security_id = optional(string, null)<br/>    description        = optional(string, "")<br/>  }))</pre> | `[]` | no |
| <a name="input_manage_rules"></a> [manage\_rules](#input\_manage\_rules) | Whether to manage rules via tencentcloud\_security\_group\_rule\_set | `bool` | `true` | no |
| <a name="input_name"></a> [name](#input\_name) | Name of the security group | `string` | n/a | yes |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Project ID | `number` | `0` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_security_group_id"></a> [security\_group\_id](#output\_security\_group\_id) | ID of the security group |
| <a name="output_security_group_name"></a> [security\_group\_name](#output\_security\_group\_name) | Name of the security group |
<!-- END_TF_DOCS -->
