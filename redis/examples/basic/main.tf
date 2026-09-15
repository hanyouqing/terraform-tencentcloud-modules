module "redis" {
  source = "../.."

  name              = "basic-redis"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  password          = var.password
  mem_size          = 1024
  type_id           = 15
  project           = "examples"
  environment       = "basic"
}
