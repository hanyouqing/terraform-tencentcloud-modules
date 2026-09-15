module "vpn" {
  source = "../.."

  vpn_gateway_name = "complete-vpngw"
  vpc_id           = var.vpc_id
  bandwidth        = 20

  customer_gateways = {
    hq = {
      name              = "hq-cgw"
      public_ip_address = var.customer_public_ip
    }
  }

  vpn_connections = {
    hq = {
      name                 = "hq-connection"
      customer_gateway_key = "hq"
      pre_share_key        = var.pre_share_key
      security_group_policy = [
        {
          local_cidr_block  = var.local_cidr
          remote_cidr_block = var.remote_cidrs
        }
      ]
    }
  }

  project     = "examples"
  environment = "complete"
}
