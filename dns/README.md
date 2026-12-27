# DNS Module

Public DNSPod records and Private DNS zones/records.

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
| [tencentcloud_dnspod_record.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/dnspod_record) | resource |
| [tencentcloud_private_dns_record.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/private_dns_record) | resource |
| [tencentcloud_private_dns_zone.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/private_dns_zone) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_dnspod_records"></a> [dnspod\_records](#input\_dnspod\_records) | Map of public DNSPod records | <pre>map(object({<br/>    domain      = string<br/>    sub_domain  = optional(string, "@")<br/>    record_type = string<br/>    record_line = optional(string, "默认")<br/>    value       = string<br/>    ttl         = optional(number, 600)<br/>    mx          = optional(number, null)<br/>    status      = optional(string, "ENABLE")<br/>    remark      = optional(string, null)<br/>    weight      = optional(number, null)<br/>  }))</pre> | `{}` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_private_records"></a> [private\_records](#input\_private\_records) | Map of private DNS records (zone\_key references private\_zones) | <pre>map(object({<br/>    zone_key     = string<br/>    sub_domain   = string<br/>    record_type  = string<br/>    record_value = string<br/>    ttl          = optional(number, 300)<br/>    weight       = optional(number, null)<br/>    mx           = optional(number, null)<br/>    status       = optional(string, "enabled")<br/>  }))</pre> | `{}` | no |
| <a name="input_private_zones"></a> [private\_zones](#input\_private\_zones) | Map of private DNS zones | <pre>map(object({<br/>    domain               = string<br/>    remark               = optional(string, "Managed by Terraform")<br/>    dns_forward_status   = optional(string, "DISABLED")<br/>    cname_speedup_status = optional(string, "ENABLED")<br/>    vpc_bindings = optional(list(object({<br/>      region      = string<br/>      uniq_vpc_id = string<br/>    })), [])<br/>  }))</pre> | `{}` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_dnspod_record_ids"></a> [dnspod\_record\_ids](#output\_dnspod\_record\_ids) | Map of DNSPod record IDs |
| <a name="output_private_record_ids"></a> [private\_record\_ids](#output\_private\_record\_ids) | Map of private DNS record IDs |
| <a name="output_private_zone_ids"></a> [private\_zone\_ids](#output\_private\_zone\_ids) | Map of private DNS zone IDs |
<!-- END_TF_DOCS -->
