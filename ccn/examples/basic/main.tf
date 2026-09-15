module "ccn" {
  source = "../.."

  name        = "basic-ccn"
  charge_type = "POSTPAID"
  project     = "examples"
  environment = "basic"
}
