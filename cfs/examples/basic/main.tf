module "cfs" {
  source = "../.."

  name              = "basic-cfs"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  access_rules = [
    {
      auth_client_ip = var.client_cidr
      rw_permission  = "rw"
    }
  ]
  project     = "examples"
  environment = "basic"
}
