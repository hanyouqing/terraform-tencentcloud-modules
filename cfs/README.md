# CFS Module

Cloud File Storage with permission group and VPC mount.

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
| [tencentcloud_cfs_access_group.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cfs_access_group) | resource |
| [tencentcloud_cfs_access_rule.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cfs_access_rule) | resource |
| [tencentcloud_cfs_file_system.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cfs_file_system) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_access_group_name"></a> [access\_group\_name](#input\_access\_group\_name) | Permission group name | `string` | `"default-cfs-pgroup"` | no |
| <a name="input_access_rules"></a> [access\_rules](#input\_access\_rules) | CFS permission group rules (prefer private CIDRs) | <pre>list(object({<br/>    auth_client_ip  = string<br/>    priority        = optional(number, 1)<br/>    rw_permission   = optional(string, "rw")<br/>    user_permission = optional(string, "no_root_squash")<br/>  }))</pre> | `[]` | no |
| <a name="input_availability_zone"></a> [availability\_zone](#input\_availability\_zone) | Availability zone | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_name"></a> [name](#input\_name) | CFS file system name | `string` | n/a | yes |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_protocol"></a> [protocol](#input\_protocol) | NFS or CIFS | `string` | `"NFS"` | no |
| <a name="input_storage_type"></a> [storage\_type](#input\_storage\_type) | SD or HP or TB | `string` | `"SD"` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet ID | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_access_group_id"></a> [access\_group\_id](#output\_access\_group\_id) | CFS access group ID |
| <a name="output_file_system_id"></a> [file\_system\_id](#output\_file\_system\_id) | CFS file system ID |
| <a name="output_mount_ip"></a> [mount\_ip](#output\_mount\_ip) | CFS mount IP |
<!-- END_TF_DOCS -->
