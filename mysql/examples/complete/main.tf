module "mysql" {
  source = "../.."

  instance_name     = "complete-mysql"
  availability_zone = var.availability_zone
  first_slave_zone  = var.first_slave_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_groups   = var.security_groups
  root_password     = var.root_password
  slave_deploy_mode = 1
  slave_sync_mode   = 1
  destroy_protect   = "on"
  engine_version    = "8.0"
  mem_size          = 8000
  volume_size       = 500
  project           = "examples"
  environment       = "complete"
}
