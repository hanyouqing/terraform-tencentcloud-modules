locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/vpn"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_vpn_gateway" "this" {
  name        = var.vpn_gateway_name
  vpc_id      = var.vpc_id
  bandwidth   = var.bandwidth
  charge_type = var.charge_type
  zone        = var.zone
  tags        = local.default_tags
}

resource "tencentcloud_vpn_customer_gateway" "this" {
  for_each = var.customer_gateways

  name              = each.value.name
  public_ip_address = each.value.public_ip_address
  tags              = local.default_tags
}

resource "tencentcloud_vpn_connection" "this" {
  for_each = var.vpn_connections

  name                       = each.value.name
  vpc_id                     = var.vpc_id
  vpn_gateway_id             = tencentcloud_vpn_gateway.this.id
  customer_gateway_id        = tencentcloud_vpn_customer_gateway.this[each.value.customer_gateway_key].id
  pre_share_key              = each.value.pre_share_key
  ike_proto_encry_algorithm  = each.value.ike_proto_encry_algorithm
  ike_proto_authen_algorithm = each.value.ike_proto_authen_algorithm
  ike_local_identity         = each.value.ike_local_identity
  ike_remote_identity        = each.value.ike_remote_identity
  ike_local_address          = each.value.ike_local_address
  ike_remote_address         = each.value.ike_remote_address
  ike_dh_group_name          = each.value.ike_dh_group_name
  ike_sa_lifetime_seconds    = each.value.ike_sa_lifetime_seconds
  ipsec_encrypt_algorithm    = each.value.ipsec_encrypt_algorithm
  ipsec_integrity_algorithm  = each.value.ipsec_integrity_algorithm
  ipsec_sa_lifetime_seconds  = each.value.ipsec_sa_lifetime_seconds
  ipsec_pfs_dh_group         = each.value.ipsec_pfs_dh_group
  tags                       = local.default_tags

  dynamic "security_group_policy" {
    for_each = each.value.security_group_policy
    content {
      local_cidr_block  = security_group_policy.value.local_cidr_block
      remote_cidr_block = security_group_policy.value.remote_cidr_block
    }
  }
}
