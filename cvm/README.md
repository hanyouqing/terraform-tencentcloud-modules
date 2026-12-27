# CVM Module

Cloud Virtual Machine module with image lookup, encrypted data disks, and private-by-default networking.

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
| [tencentcloud_instance.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/instance) | resource |
| [tencentcloud_images.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/data-sources/images) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_allocate_public_ip"></a> [allocate\_public\_ip](#input\_allocate\_public\_ip) | Allocate public IP (prefer false for private workloads) | `bool` | `false` | no |
| <a name="input_availability_zone"></a> [availability\_zone](#input\_availability\_zone) | Availability zone | `string` | n/a | yes |
| <a name="input_cam_role_name"></a> [cam\_role\_name](#input\_cam\_role\_name) | CAM role name attached to the instance | `string` | `null` | no |
| <a name="input_data_disks"></a> [data\_disks](#input\_data\_disks) | Optional data disks | <pre>list(object({<br/>    data_disk_type         = string<br/>    data_disk_size         = number<br/>    encrypt                = optional(bool, true)<br/>    delete_with_instance   = optional(bool, true)<br/>    throughput_performance = optional(number, null)<br/>  }))</pre> | `[]` | no |
| <a name="input_disable_monitor_service"></a> [disable\_monitor\_service](#input\_disable\_monitor\_service) | Disable cloud monitor agent | `bool` | `false` | no |
| <a name="input_disable_security_service"></a> [disable\_security\_service](#input\_disable\_security\_service) | Disable YunJing security agent | `bool` | `false` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_hostname"></a> [hostname](#input\_hostname) | Hostname prefix | `string` | `null` | no |
| <a name="input_image_id"></a> [image\_id](#input\_image\_id) | Image ID. If null, resolved from image\_os\_name filters. | `string` | `null` | no |
| <a name="input_image_os_name"></a> [image\_os\_name](#input\_image\_os\_name) | OS name filter used when image\_id is null | `string` | `"Ubuntu Server 22.04 LTS"` | no |
| <a name="input_instance_charge_type"></a> [instance\_charge\_type](#input\_instance\_charge\_type) | POSTPAID\_BY\_HOUR or PREPAID | `string` | `"POSTPAID_BY_HOUR"` | no |
| <a name="input_instance_count"></a> [instance\_count](#input\_instance\_count) | Number of instances to create | `number` | `1` | no |
| <a name="input_instance_name"></a> [instance\_name](#input\_instance\_name) | Base name for CVM instances | `string` | n/a | yes |
| <a name="input_instance_type"></a> [instance\_type](#input\_instance\_type) | CVM instance type (e.g. S5.MEDIUM4) | `string` | `"S5.MEDIUM4"` | no |
| <a name="input_internet_max_bandwidth_out"></a> [internet\_max\_bandwidth\_out](#input\_internet\_max\_bandwidth\_out) | Public outbound bandwidth Mbps when allocate\_public\_ip is true | `number` | `10` | no |
| <a name="input_key_ids"></a> [key\_ids](#input\_key\_ids) | SSH key pair IDs | `list(string)` | `[]` | no |
| <a name="input_password"></a> [password](#input\_password) | Login password (mutually exclusive with key\_ids / key\_name in practice) | `string` | `null` | no |
| <a name="input_placement_group_id"></a> [placement\_group\_id](#input\_placement\_group\_id) | Placement group ID | `string` | `null` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_security_group_ids"></a> [security\_group\_ids](#input\_security\_group\_ids) | Security group IDs | `list(string)` | `[]` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet ID | `string` | n/a | yes |
| <a name="input_system_disk_size"></a> [system\_disk\_size](#input\_system\_disk\_size) | System disk size in GB | `number` | `50` | no |
| <a name="input_system_disk_type"></a> [system\_disk\_type](#input\_system\_disk\_type) | System disk type | `string` | `"CLOUD_PREMIUM"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |
| <a name="input_user_data_raw"></a> [user\_data\_raw](#input\_user\_data\_raw) | User data script (plain text; module base64-encodes) | `string` | `null` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_instance_ids"></a> [instance\_ids](#output\_instance\_ids) | List of CVM instance IDs |
| <a name="output_instance_names"></a> [instance\_names](#output\_instance\_names) | Instance names |
| <a name="output_instance_private_ips"></a> [instance\_private\_ips](#output\_instance\_private\_ips) | Private IPs |
| <a name="output_instance_public_ips"></a> [instance\_public\_ips](#output\_instance\_public\_ips) | Public IPs (empty when allocate\_public\_ip is false) |
<!-- END_TF_DOCS -->
