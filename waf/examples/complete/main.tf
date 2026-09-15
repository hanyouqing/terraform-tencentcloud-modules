module "waf" {
  source = "../.."

  saas_domains = {
    web = {
      instance_id   = var.waf_instance_id
      domain        = var.domain
      src_list      = var.origin_ips
      load_balance  = "2"
      weights       = [50, 50]
      is_cdn        = 1
      https_rewrite = 1
      ports = [
        {
          port              = "80"
          protocol          = "http"
          upstream_port     = "80"
          upstream_protocol = "http"
        },
        {
          port              = "443"
          protocol          = "https"
          upstream_port     = "443"
          upstream_protocol = "https"
        }
      ]
    }
  }

  project     = "examples"
  environment = "complete"
}
