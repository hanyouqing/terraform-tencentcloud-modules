module "cdn" {
  source = "../.."

  domains = {
    web = {
      domain      = var.domain
      origin_type = "ip"
      origin_list = [var.origin_ip]
      area        = "mainland"
    }
  }

  project     = "examples"
  environment = "basic"
}
