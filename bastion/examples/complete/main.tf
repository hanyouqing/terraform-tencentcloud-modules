module "bastion" {
  source = "../.."

  deploy_region     = var.region
  deploy_zone       = var.deploy_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  vpc_cidr_block    = var.vpc_cidr_block
  cidr_block        = var.cidr_block
  resource_edition  = "pro"
  resource_node     = 100
  package_bandwidth = 4
  project           = "examples"
  environment       = "complete"
}
