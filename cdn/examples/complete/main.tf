module "cdn" {
  source = "../.."

  domains = {
    web = {
      domain                = var.domain
      service_type          = "web"
      area                  = "overseas"
      origin_type           = "domain"
      origin_list           = [var.origin_domain]
      https_switch          = "off"
      force_redirect_switch = "off"
    }
  }

  project     = "examples"
  environment = "complete"
}
