module "cfs" {
  source = "../.."

  name              = "complete-cfs"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  storage_type      = "HP"
  access_rules = [
    {
      auth_client_ip  = "10.0.0.0/8"
      priority        = 1
      rw_permission   = "rw"
      user_permission = "no_root_squash"
    }
  ]
  project     = "examples"
  environment = "complete"
}
