module "cvm" {
  source = "../.."

  instance_name      = "basic-cvm"
  availability_zone  = var.availability_zone
  vpc_id             = var.vpc_id
  subnet_id          = var.subnet_id
  security_group_ids = var.security_group_ids
  key_ids            = var.key_ids
  allocate_public_ip = false
  project            = "examples"
  environment        = "basic"
}
