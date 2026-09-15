module "clb" {
  source = "../.."

  clb_name     = "basic-internal-clb"
  network_type = "INTERNAL"
  vpc_id       = var.vpc_id
  subnet_id    = var.subnet_id
  project      = "examples"
  environment  = "basic"

  listeners = {
    http = {
      protocol = "HTTP"
      port     = 80
    }
  }
}
