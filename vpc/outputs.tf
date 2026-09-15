output "vpc_id" {
  description = "ID of the VPC"
  value       = tencentcloud_vpc.this.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = tencentcloud_vpc.this.cidr_block
}

output "vpc_name" {
  description = "Name of the VPC"
  value       = tencentcloud_vpc.this.name
}

output "default_route_table_id" {
  description = "Default route table ID created with the VPC"
  value       = tencentcloud_vpc.this.default_route_table_id
}

output "public_subnet_ids" {
  description = "Map of public subnet IDs"
  value       = { for k, v in tencentcloud_subnet.public : k => v.id }
}

output "private_subnet_ids" {
  description = "Map of private subnet IDs"
  value       = { for k, v in tencentcloud_subnet.private : k => v.id }
}

output "public_subnet_cidrs" {
  description = "Map of public subnet CIDR blocks"
  value       = { for k, v in tencentcloud_subnet.public : k => v.cidr_block }
}

output "private_subnet_cidrs" {
  description = "Map of private subnet CIDR blocks"
  value       = { for k, v in tencentcloud_subnet.private : k => v.cidr_block }
}

output "public_route_table_ids" {
  description = "Map of public route table IDs"
  value       = { for k, v in tencentcloud_route_table.public : k => v.id }
}

output "private_route_table_ids" {
  description = "Map of private route table IDs"
  value       = { for k, v in tencentcloud_route_table.private : k => v.id }
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway"
  value       = var.create_nat_gateway ? tencentcloud_nat_gateway.this[0].id : null
}

output "nat_eip_public_ips" {
  description = "Public IPs bound to the NAT gateway"
  value       = [for e in tencentcloud_eip.nat : e.public_ip]
}
