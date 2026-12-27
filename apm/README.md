# APM Module

Application Performance Monitoring (trace / span) business systems.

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
| [tencentcloud_apm_instance.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/apm_instance) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_description"></a> [description](#input\_description) | Description | `string` | `"Managed by Terraform"` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_name"></a> [name](#input\_name) | APM business system name | `string` | n/a | yes |
| <a name="input_pay_mode"></a> [pay\_mode](#input\_pay\_mode) | 0 pay-as-you-go, 1 prepaid (whitelist) | `number` | `null` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_span_daily_counters"></a> [span\_daily\_counters](#input\_span\_daily\_counters) | Daily span quota (0 = unlimited / default) | `number` | `0` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |
| <a name="input_trace_duration"></a> [trace\_duration](#input\_trace\_duration) | Trace retention days | `number` | `15` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_instance_id"></a> [instance\_id](#output\_instance\_id) | APM instance ID |
<!-- END_TF_DOCS -->
