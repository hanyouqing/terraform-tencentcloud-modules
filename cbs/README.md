# CBS Module

Encrypted Cloud Block Storage disks with optional instance attachment.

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
| [tencentcloud_cbs_storage.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cbs_storage) | resource |
| [tencentcloud_cbs_storage_attachment.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cbs_storage_attachment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_disks"></a> [disks](#input\_disks) | Map of CBS disks to create | <pre>map(object({<br/>    availability_zone      = string<br/>    storage_size           = number<br/>    storage_type           = optional(string, "CLOUD_PREMIUM")<br/>    encrypt                = optional(bool, true)<br/>    disk_name              = optional(string, null)<br/>    charge_type            = optional(string, "POSTPAID_BY_HOUR")<br/>    snapshot_id            = optional(string, null)<br/>    throughput_performance = optional(number, null)<br/>    attach_instance_id     = optional(string, null)<br/>  }))</pre> | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_disk_ids"></a> [disk\_ids](#output\_disk\_ids) | Map of CBS disk IDs |
<!-- END_TF_DOCS -->
