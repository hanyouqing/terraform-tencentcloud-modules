# SCF Module

Serverless Cloud Function — event / AI inference glue / lightweight APIs.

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
| [tencentcloud_scf_function.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_function) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_functions"></a> [functions](#input\_functions) | Map of SCF functions (provide zip\_file or COS location) | <pre>map(object({<br/>    name              = string<br/>    handler           = string<br/>    runtime           = string<br/>    description       = optional(string, "Managed by Terraform")<br/>    mem_size          = optional(number, 128)<br/>    timeout           = optional(number, 3)<br/>    namespace         = optional(string, "default")<br/>    zip_file          = optional(string)<br/>    cos_bucket_name   = optional(string)<br/>    cos_object_name   = optional(string)<br/>    cos_bucket_region = optional(string)<br/>    vpc_id            = optional(string)<br/>    subnet_id         = optional(string)<br/>    enable_public_net = optional(bool, false)<br/>    environment       = optional(map(string), {})<br/>    tags              = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_function_ids"></a> [function\_ids](#output\_function\_ids) | Map of function keys to IDs |
| <a name="output_function_names"></a> [function\_names](#output\_function\_names) | Map of function keys to names |
<!-- END_TF_DOCS -->
