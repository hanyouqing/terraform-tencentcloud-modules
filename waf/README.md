# WAF Module

WAF SaaS domain protection. Instance IDs are usually purchased in console first.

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
| [tencentcloud_waf_saas_domain.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/waf_saas_domain) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_saas_domains"></a> [saas\_domains](#input\_saas\_domains) | Map of WAF SaaS domains | <pre>map(object({<br/>    instance_id     = string<br/>    domain          = string<br/>    upstream_type   = optional(number, 0)<br/>    src_list        = optional(list(string), [])<br/>    upstream_domain = optional(string, null)<br/>    load_balance    = optional(string, "0")<br/>    weights         = optional(list(number), [])<br/>    is_cdn          = optional(number, 0)<br/>    https_rewrite   = optional(number, 0)<br/>    status          = optional(number, 1)<br/>    ports = list(object({<br/>      port              = string<br/>      protocol          = string<br/>      upstream_port     = string<br/>      upstream_protocol = string<br/>    }))<br/>  }))</pre> | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_domain_ids"></a> [domain\_ids](#output\_domain\_ids) | Map of WAF domain IDs |
| <a name="output_saas_domain_ids"></a> [saas\_domain\_ids](#output\_saas\_domain\_ids) | Map of WAF SaaS domain resource IDs |
<!-- END_TF_DOCS -->
