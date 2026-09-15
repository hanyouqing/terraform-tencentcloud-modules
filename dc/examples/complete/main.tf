module "dc" {
  source = "../.."

  name                = "complete-dcg-ccn"
  network_type        = "CCN"
  network_instance_id = var.ccn_id
  gateway_type        = "NORMAL"
  project             = "examples"
  environment         = "complete"
}
