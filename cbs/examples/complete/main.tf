module "cbs" {
  source = "../.."

  disks = {
    data = {
      availability_zone  = var.availability_zone
      storage_size       = 500
      storage_type       = "CLOUD_SSD"
      encrypt            = true
      attach_instance_id = var.instance_id
    }
  }

  project     = "examples"
  environment = "complete"
}
