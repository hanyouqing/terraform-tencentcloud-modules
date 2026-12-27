# VPN Module

Site-to-site VPN gateway, customer gateways, and IPsec connections.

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
| [tencentcloud_vpn_connection.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/vpn_connection) | resource |
| [tencentcloud_vpn_customer_gateway.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/vpn_customer_gateway) | resource |
| [tencentcloud_vpn_gateway.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/vpn_gateway) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_bandwidth"></a> [bandwidth](#input\_bandwidth) | VPN gateway bandwidth Mbps | `number` | `10` | no |
| <a name="input_charge_type"></a> [charge\_type](#input\_charge\_type) | POSTPAID\_BY\_HOUR or PREPAID\_BY\_MONTH | `string` | `"POSTPAID_BY_HOUR"` | no |
| <a name="input_customer_gateways"></a> [customer\_gateways](#input\_customer\_gateways) | Customer (on-prem) gateways | <pre>map(object({<br/>    name              = string<br/>    public_ip_address = string<br/>  }))</pre> | `{}` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID | `string` | n/a | yes |
| <a name="input_vpn_connections"></a> [vpn\_connections](#input\_vpn\_connections) | Site-to-site VPN connections. Treat pre\_share\_key as secret; do not commit real values. | <pre>map(object({<br/>    name                       = string<br/>    customer_gateway_key       = string<br/>    pre_share_key              = string<br/>    ike_proto_encry_algorithm  = optional(string, "3DES-CBC")<br/>    ike_proto_authen_algorithm = optional(string, "MD5")<br/>    ike_local_identity         = optional(string, "ADDRESS")<br/>    ike_remote_identity        = optional(string, "ADDRESS")<br/>    ike_local_address          = optional(string, null)<br/>    ike_remote_address         = optional(string, null)<br/>    ike_dh_group_name          = optional(string, "GROUP1")<br/>    ike_sa_lifetime_seconds    = optional(number, 86400)<br/>    ipsec_encrypt_algorithm    = optional(string, "3DES-CBC")<br/>    ipsec_integrity_algorithm  = optional(string, "MD5")<br/>    ipsec_sa_lifetime_seconds  = optional(number, 3600)<br/>    ipsec_pfs_dh_group         = optional(string, "DH-GROUP1")<br/>    security_group_policy = list(object({<br/>      local_cidr_block  = string<br/>      remote_cidr_block = list(string)<br/>    }))<br/>  }))</pre> | `{}` | no |
| <a name="input_vpn_gateway_name"></a> [vpn\_gateway\_name](#input\_vpn\_gateway\_name) | VPN gateway name | `string` | n/a | yes |
| <a name="input_zone"></a> [zone](#input\_zone) | Availability zone for VPN gateway | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_customer_gateway_ids"></a> [customer\_gateway\_ids](#output\_customer\_gateway\_ids) | Map of customer gateway IDs |
| <a name="output_vpn_connection_ids"></a> [vpn\_connection\_ids](#output\_vpn\_connection\_ids) | Map of VPN connection IDs |
| <a name="output_vpn_gateway_id"></a> [vpn\_gateway\_id](#output\_vpn\_gateway\_id) | VPN gateway ID |
| <a name="output_vpn_gateway_public_ip"></a> [vpn\_gateway\_public\_ip](#output\_vpn\_gateway\_public\_ip) | VPN gateway public IP |
<!-- END_TF_DOCS -->
