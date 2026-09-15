module "waf" {
  source = "../.."

  saas_domains = {
    web = {
      instance_id = var.waf_instance_id
      domain      = var.domain
      src_list    = [var.origin_ip]
      ports = [
        {
          port              = "80"
          protocol          = "http"
          upstream_port     = "80"
          upstream_protocol = "http"
        }
      ]
    }
  }

  project     = "examples"
  environment = "basic"
}
