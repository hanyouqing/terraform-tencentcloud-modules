locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/redis"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_redis_instance" "this" {
  name               = var.name
  availability_zone  = var.availability_zone
  type_id            = var.type_id
  mem_size           = var.mem_size
  password           = var.password
  vpc_id             = var.vpc_id
  subnet_id          = var.subnet_id
  security_groups    = length(var.security_groups) > 0 ? var.security_groups : null
  port               = var.port
  charge_type        = var.charge_type
  redis_shard_num    = var.redis_shard_num
  redis_replicas_num = var.redis_replicas_num
  replica_zone_ids   = length(var.replica_zone_ids) > 0 ? var.replica_zone_ids : null
  replicas_read_only = var.replicas_read_only
  tags               = local.default_tags
}
