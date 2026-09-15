module "cbs" {
  source = "../.."

  disks = {
    data = {
      availability_zone = var.availability_zone
      storage_size      = 100
      storage_type      = "CLOUD_PREMIUM"
      encrypt           = true
    }
  }

  project     = "examples"
  environment = "basic"
}
