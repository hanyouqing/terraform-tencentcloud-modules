module "mysql" {
  source = "../.."

  instance_name     = "basic-mysql"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_groups   = var.security_groups
  root_password     = var.root_password
  slave_deploy_mode = 0
  destroy_protect   = "off"
  mem_size          = 2000
  volume_size       = 100
  project           = "examples"
  environment       = "basic"
}
