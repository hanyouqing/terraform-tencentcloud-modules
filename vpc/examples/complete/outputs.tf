output "vpc_id" {
  value = module.vpc.vpc_id
}

output "nat_gateway_id" {
  value = module.vpc.nat_gateway_id
}

output "nat_eip_public_ips" {
  value = module.vpc.nat_eip_public_ips
}
