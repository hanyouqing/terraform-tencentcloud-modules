# Monitor Module

Cloud Monitor alarm notices and policies.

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
| [tencentcloud_monitor_alarm_notice.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/monitor_alarm_notice) | resource |
| [tencentcloud_monitor_alarm_policy.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/monitor_alarm_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_alarm_policies"></a> [alarm\_policies](#input\_alarm\_policies) | Map of Cloud Monitor alarm policies | <pre>map(object({<br/>    policy_name  = string<br/>    monitor_type = optional(string, "MT_QCE")<br/>    enable       = optional(bool, true)<br/>    namespace    = string<br/>    notice_ids   = optional(list(string), [])<br/>    conditions = list(object({<br/>      metric_name      = string<br/>      operator         = string<br/>      value            = string<br/>      period           = optional(number, 60)<br/>      continue_period  = optional(number, 5)<br/>      notice_frequency = optional(number, 3600)<br/>    }))<br/>  }))</pre> | `{}` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_notice_channels"></a> [notice\_channels](#input\_notice\_channels) | Channels: EMAIL, SMS, SITE, CALL, WECHAT, etc. | `list(string)` | <pre>[<br/>  "EMAIL",<br/>  "SMS"<br/>]</pre> | no |
| <a name="input_notice_name"></a> [notice\_name](#input\_notice\_name) | Optional notice template name | `string` | `null` | no |
| <a name="input_notice_user_ids"></a> [notice\_user\_ids](#input\_notice\_user\_ids) | User IDs for notice template | `list(string)` | `[]` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_alarm_policy_ids"></a> [alarm\_policy\_ids](#output\_alarm\_policy\_ids) | Map of alarm policy IDs |
| <a name="output_notice_id"></a> [notice\_id](#output\_notice\_id) | Alarm notice ID |
<!-- END_TF_DOCS -->
