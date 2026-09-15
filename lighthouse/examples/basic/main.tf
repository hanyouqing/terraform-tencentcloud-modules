module "lighthouse" {
  source = "../.."

  instances = {
    web = {
      instance_name = "basic-lh"
      bundle_id     = var.bundle_id
      blueprint_id  = var.blueprint_id
      zone          = var.zone
    }
  }

  project     = "examples"
  environment = "basic"
}
