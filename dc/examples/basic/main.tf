module "dc" {
  source = "../.."

  name                = "basic-dcg"
  network_type        = "VPC"
  network_instance_id = var.vpc_id
  project             = "examples"
  environment         = "basic"
}
