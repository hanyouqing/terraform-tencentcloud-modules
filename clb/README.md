# CLB Module

Cloud Load Balancer with listeners and backend attachments.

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
| [tencentcloud_clb_attachment.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/clb_attachment) | resource |
| [tencentcloud_clb_instance.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/clb_instance) | resource |
| [tencentcloud_clb_listener.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/clb_listener) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_clb_name"></a> [clb\_name](#input\_clb\_name) | CLB instance name | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_internet_bandwidth_max_out"></a> [internet\_bandwidth\_max\_out](#input\_internet\_bandwidth\_max\_out) | Max outbound bandwidth for OPEN CLB | `number` | `10` | no |
| <a name="input_internet_charge_type"></a> [internet\_charge\_type](#input\_internet\_charge\_type) | TRAFFIC\_POSTPAID\_BY\_HOUR or BANDWIDTH\_POSTPAID\_BY\_HOUR | `string` | `"TRAFFIC_POSTPAID_BY_HOUR"` | no |
| <a name="input_listeners"></a> [listeners](#input\_listeners) | Map of CLB listeners | <pre>map(object({<br/>    protocol                  = string<br/>    port                      = number<br/>    listener_name             = optional(string, null)<br/>    scheduler                 = optional(string, "WRR")<br/>    session_expire_time       = optional(number, 0)<br/>    health_check              = optional(bool, true)<br/>    health_check_type         = optional(string, null)<br/>    health_check_port         = optional(number, null)<br/>    health_check_interval     = optional(number, 5)<br/>    health_check_health_num   = optional(number, 3)<br/>    health_check_unhealth_num = optional(number, 3)<br/>    certificate_id            = optional(string, null)<br/>    sni_switch                = optional(bool, false)<br/>  }))</pre> | `{}` | no |
| <a name="input_network_type"></a> [network\_type](#input\_network\_type) | OPEN or INTERNAL | `string` | `"INTERNAL"` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Project ID | `number` | `0` | no |
| <a name="input_security_groups"></a> [security\_groups](#input\_security\_groups) | Security group IDs | `list(string)` | `[]` | no |
| <a name="input_sla_type"></a> [sla\_type](#input\_sla\_type) | Performance specification (e.g. clb.c2.medium). Empty uses shared. | `string` | `null` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet ID (required for INTERNAL) | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |
| <a name="input_targets"></a> [targets](#input\_targets) | Backend targets attached to listeners | <pre>map(object({<br/>    listener_key = string<br/>    instance_id  = optional(string, null)<br/>    eni_ip       = optional(string, null)<br/>    port         = number<br/>    weight       = optional(number, 10)<br/>  }))</pre> | `{}` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_clb_id"></a> [clb\_id](#output\_clb\_id) | CLB instance ID |
| <a name="output_clb_vip"></a> [clb\_vip](#output\_clb\_vip) | CLB VIP addresses |
| <a name="output_listener_ids"></a> [listener\_ids](#output\_listener\_ids) | Map of listener IDs |
<!-- END_TF_DOCS -->
