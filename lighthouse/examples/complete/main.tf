module "lighthouse" {
  source = "../.."

  firewall_template_name = "complete-lh-fw"
  instances = {
    app = {
      instance_name = "complete-lh"
      bundle_id     = var.bundle_id
      blueprint_id  = var.blueprint_id
      zone          = var.zone
      period        = 1
      renew_flag    = "NOTIFY_AND_AUTO_RENEW"
    }
  }

  project     = "examples"
  environment = "complete"
}
