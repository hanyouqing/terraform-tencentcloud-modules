output "vpn_gateway_id" {
  description = "VPN gateway ID"
  value       = tencentcloud_vpn_gateway.this.id
}

output "vpn_gateway_public_ip" {
  description = "VPN gateway public IP"
  value       = tencentcloud_vpn_gateway.this.public_ip_address
}

output "customer_gateway_ids" {
  description = "Map of customer gateway IDs"
  value       = { for k, v in tencentcloud_vpn_customer_gateway.this : k => v.id }
}

output "vpn_connection_ids" {
  description = "Map of VPN connection IDs"
  value       = { for k, v in tencentcloud_vpn_connection.this : k => v.id }
}
