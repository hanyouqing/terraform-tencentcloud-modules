# COS Module

Cloud Object Storage with private ACL, AES256 encryption, and versioning enabled by default.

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
| [tencentcloud_cos_bucket.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cos_bucket) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_buckets"></a> [buckets](#input\_buckets) | Map of COS buckets. bucket format: name-appid | <pre>map(object({<br/>    bucket                     = string<br/>    acl                        = optional(string, "private")<br/>    versioning_enable          = optional(bool, true)<br/>    encryption_algorithm       = optional(string, "AES256")<br/>    force_clean                = optional(bool, false)<br/>    multi_az                   = optional(bool, false)<br/>    enable_intelligent_tiering = optional(bool, false)<br/>    lifecycle_rules = optional(list(object({<br/>      id                                 = optional(string, null)<br/>      filter_prefix                      = optional(string, "")<br/>      expiration_days                    = optional(number, null)<br/>      noncurrent_version_expiration_days = optional(number, null)<br/>      transition = optional(list(object({<br/>        days          = number<br/>        storage_class = string<br/>      })), [])<br/>    })), [])<br/>  }))</pre> | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_bucket_ids"></a> [bucket\_ids](#output\_bucket\_ids) | Map of COS bucket IDs |
| <a name="output_bucket_urls"></a> [bucket\_urls](#output\_bucket\_urls) | Map of COS bucket URLs |
<!-- END_TF_DOCS -->
