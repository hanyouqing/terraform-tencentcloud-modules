module "dns" {
  source = "../.."

  private_zones = {
    internal = {
      domain = var.private_domain
      vpc_bindings = [
        {
          region      = var.region
          uniq_vpc_id = var.vpc_id
        }
      ]
    }
  }

  private_records = {
    app = {
      zone_key     = "internal"
      sub_domain   = "app"
      record_type  = "A"
      record_value = var.app_ip
      status       = "enabled"
    }
  }

  project     = "examples"
  environment = "complete"
}
