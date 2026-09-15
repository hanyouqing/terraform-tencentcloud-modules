module "vpn" {
  source = "../.."

  vpn_gateway_name = "basic-vpngw"
  vpc_id           = var.vpc_id
  bandwidth        = 5
  project          = "examples"
  environment      = "basic"
}
