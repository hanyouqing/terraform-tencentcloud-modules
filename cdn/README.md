# CDN Module

Tencent Cloud CDN acceleration domains.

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
| [tencentcloud_cdn_domain.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cdn_domain) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_domains"></a> [domains](#input\_domains) | Map of CDN domains | <pre>map(object({<br/>    domain                = string<br/>    service_type          = optional(string, "web")<br/>    area                  = optional(string, "mainland")<br/>    origin_type           = string<br/>    origin_list           = list(string)<br/>    origin_pull_protocol  = optional(string, "follow")<br/>    https_switch          = optional(string, "off")<br/>    http2_switch          = optional(string, "off")<br/>    force_redirect_switch = optional(string, "off")<br/>    force_redirect_type   = optional(string, "https")<br/>    range_origin_switch   = optional(string, "off")<br/>  }))</pre> | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_domain_ids"></a> [domain\_ids](#output\_domain\_ids) | Map of CDN domain resource IDs |
| <a name="output_domains"></a> [domains](#output\_domains) | Map of CDN domain names |
<!-- END_TF_DOCS -->
