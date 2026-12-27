# KMS / SSM Module

Customer master keys and Secrets Manager secrets.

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
| [tencentcloud_kms_key.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/kms_key) | resource |
| [tencentcloud_ssm_secret.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/ssm_secret) | resource |
| [tencentcloud_ssm_secret_version.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/ssm_secret_version) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_keys"></a> [keys](#input\_keys) | Map of CMK keys | <pre>map(object({<br/>    alias                         = string<br/>    description                   = optional(string, "Managed by Terraform")<br/>    key_usage                     = optional(string, "ENCRYPT_DECRYPT")<br/>    is_enabled                    = optional(bool, true)<br/>    pending_delete_window_in_days = optional(number, 7)<br/>    rotation_enabled              = optional(bool, true)<br/>    tags                          = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_secrets"></a> [secrets](#input\_secrets) | Map of SSM secrets. Treat secret\_string as confidential; do not commit real values. | <pre>map(object({<br/>    secret_name             = string<br/>    description             = optional(string, "Managed by Terraform")<br/>    secret_type             = optional(number, 0)<br/>    kms_key_id              = optional(string, null)<br/>    recovery_window_in_days = optional(number, 7)<br/>    is_enabled              = optional(bool, true)<br/>    secret_string           = optional(string, null)<br/>  }))</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_key_ids"></a> [key\_ids](#output\_key\_ids) | Map of KMS key IDs |
| <a name="output_secret_names"></a> [secret\_names](#output\_secret\_names) | Map of SSM secret names |
<!-- END_TF_DOCS -->
