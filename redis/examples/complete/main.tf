module "redis" {
  source = "../.."

  name               = "complete-redis"
  availability_zone  = var.availability_zone
  vpc_id             = var.vpc_id
  subnet_id          = var.subnet_id
  security_groups    = var.security_groups
  password           = var.password
  mem_size           = 4096
  type_id            = 16
  redis_shard_num    = 1
  redis_replicas_num = 2
  replica_zone_ids   = var.replica_zone_ids
  replicas_read_only = true
  project            = "examples"
  environment        = "complete"
}
