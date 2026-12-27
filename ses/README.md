# SES Module

Simple Email Service domains and sender addresses.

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
| [tencentcloud_ses_domain.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/ses_domain) | resource |
| [tencentcloud_ses_email_address.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/ses_email_address) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_domains"></a> [domains](#input\_domains) | Map of SES sender domains | <pre>map(object({<br/>    email_identity = string<br/>    dkim_option    = optional(number, 1)<br/>  }))</pre> | `{}` | no |
| <a name="input_email_addresses"></a> [email\_addresses](#input\_email\_addresses) | Map of SES sender email addresses | <pre>map(object({<br/>    email_address     = string<br/>    email_sender_name = optional(string, null)<br/>    smtp_password     = optional(string, null)<br/>  }))</pre> | `{}` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_domain_attributes"></a> [domain\_attributes](#output\_domain\_attributes) | DNS records required to verify SES domains |
| <a name="output_domain_ids"></a> [domain\_ids](#output\_domain\_ids) | Map of SES domain IDs |
| <a name="output_email_address_ids"></a> [email\_address\_ids](#output\_email\_address\_ids) | Map of SES email address IDs |
<!-- END_TF_DOCS -->
