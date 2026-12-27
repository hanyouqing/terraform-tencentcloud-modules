# TCR Module

Tencent Container Registry (container image repository for CI/CD).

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
| [tencentcloud_tcr_instance.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/tcr_instance) | resource |
| [tencentcloud_tcr_namespace.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/tcr_namespace) | resource |
| [tencentcloud_tcr_repository.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/tcr_repository) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_instance_type"></a> [instance\_type](#input\_instance\_type) | basic / standard / premium | `string` | `"basic"` | no |
| <a name="input_name"></a> [name](#input\_name) | TCR instance name | `string` | n/a | yes |
| <a name="input_namespaces"></a> [namespaces](#input\_namespaces) | Map of TCR namespaces | <pre>map(object({<br/>    is_public      = optional(bool, false)<br/>    is_auto_scan   = optional(bool, false)<br/>    is_prevent_vul = optional(bool, false)<br/>    severity       = optional(string, "medium")<br/>  }))</pre> | `{}` | no |
| <a name="input_open_public_operation"></a> [open\_public\_operation](#input\_open\_public\_operation) | Enable public network access | `bool` | `false` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_repositories"></a> [repositories](#input\_repositories) | Map of TCR repositories | <pre>map(object({<br/>    namespace_key = string<br/>    brief_desc    = optional(string, "")<br/>    description   = optional(string, "Managed by Terraform")<br/>  }))</pre> | `{}` | no |
| <a name="input_security_policies"></a> [security\_policies](#input\_security\_policies) | Public access allowlist when open\_public\_operation is true | <pre>list(object({<br/>    cidr_block  = string<br/>    description = optional(string, "")<br/>  }))</pre> | `[]` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_instance_id"></a> [instance\_id](#output\_instance\_id) | TCR instance ID |
| <a name="output_internal_endpoint"></a> [internal\_endpoint](#output\_internal\_endpoint) | TCR internal endpoint |
| <a name="output_namespace_ids"></a> [namespace\_ids](#output\_namespace\_ids) | Map of namespace IDs/names |
| <a name="output_public_domain"></a> [public\_domain](#output\_public\_domain) | TCR public domain |
| <a name="output_repository_ids"></a> [repository\_ids](#output\_repository\_ids) | Map of repository IDs |
<!-- END_TF_DOCS -->
