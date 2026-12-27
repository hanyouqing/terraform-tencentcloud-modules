# Lighthouse Module

Tencent Cloud Lighthouse (轻量应用服务器) instances with optional firewall template.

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
| [tencentcloud_lighthouse_firewall_template.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/lighthouse_firewall_template) | resource |
| [tencentcloud_lighthouse_instance.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/lighthouse_instance) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_create_firewall_template"></a> [create\_firewall\_template](#input\_create\_firewall\_template) | Create an empty firewall template and attach to instances without an explicit template | `bool` | `true` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_firewall_template_name"></a> [firewall\_template\_name](#input\_firewall\_template\_name) | Firewall template name | `string` | `"tf-lighthouse-fw"` | no |
| <a name="input_instances"></a> [instances](#input\_instances) | Map of Lighthouse instances | <pre>map(object({<br/>    instance_name        = string<br/>    bundle_id            = string<br/>    blueprint_id         = string<br/>    zone                 = optional(string, null)<br/>    period               = optional(number, 1)<br/>    renew_flag           = optional(string, "NOTIFY_AND_MANUAL_RENEW")<br/>    firewall_template_id = optional(string, null)<br/>  }))</pre> | n/a | yes |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_firewall_template_id"></a> [firewall\_template\_id](#output\_firewall\_template\_id) | Firewall template ID |
| <a name="output_instance_ids"></a> [instance\_ids](#output\_instance\_ids) | Map of Lighthouse instance IDs |
| <a name="output_private_addresses"></a> [private\_addresses](#output\_private\_addresses) | Map of private addresses |
| <a name="output_public_addresses"></a> [public\_addresses](#output\_public\_addresses) | Map of public addresses |
<!-- END_TF_DOCS -->
