# Direct Connect Gateway Module

Direct Connect Gateway (专线网关). Physical dedicated lines (海外/境内专线电路) are typically ordered in the console; this module manages the **DC Gateway** attached to VPC or CCN.

## Physical dedicated line (电路) inventory

Physical circuits are **not** first-class Terraform resources in most accounts. Track them as inventory and wire the resulting gateway IDs into this module.

| Step | Owner | Notes |
|------|-------|-------|
| 1. Order circuit | Console / account manager | Choose region, port type, bandwidth, carrier (境内/海外) |
| 2. Cross-connect / LOA | Colo / ISP | Complete LOA/CFA; wait for port readiness |
| 3. Create DC Gateway | **This module** | `network_type = VPC` or `CCN` |
| 4. Associate circuit ↔ gateway | Console / support | Bind physical connection to DCG |
| 5. Routes | BGP or static | For CCN DCG set `cnn_route_type` (`BGP` / `STATIC`) |

Keep circuit IDs, LOA ticket numbers, and peer ASN in your CMDB / `terragrunt` inputs comments — do not commit secrets.

## Examples

- [`examples/basic`](./examples/basic) — single VPC-attached DCG
- [`examples/complete`](./examples/complete) — CCN-oriented DCG options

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
| [tencentcloud_dc_gateway.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/dc_gateway) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cnn_route_type"></a> [cnn\_route\_type](#input\_cnn\_route\_type) | BGP or STATIC (CCN DCG) | `string` | `null` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_gateway_type"></a> [gateway\_type](#input\_gateway\_type) | NORMAL or NAT (CCN only supports NORMAL) | `string` | `"NORMAL"` | no |
| <a name="input_name"></a> [name](#input\_name) | DC Gateway name | `string` | n/a | yes |
| <a name="input_network_instance_id"></a> [network\_instance\_id](#input\_network\_instance\_id) | VPC ID or CCN ID depending on network\_type | `string` | n/a | yes |
| <a name="input_network_type"></a> [network\_type](#input\_network\_type) | VPC or CCN | `string` | `"VPC"` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_dc_gateway_id"></a> [dc\_gateway\_id](#output\_dc\_gateway\_id) | Direct Connect Gateway ID |
<!-- END_TF_DOCS -->
