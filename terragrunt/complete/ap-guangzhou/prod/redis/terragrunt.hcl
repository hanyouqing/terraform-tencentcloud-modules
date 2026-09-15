include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "vpc" {
  config_path = "../vpc"
}

dependency "sg" {
  config_path = "../security-group"
}

terraform {
  source = "${get_repo_root()}//redis"
}

inputs = {
  name               = "prod-redis"
  availability_zone  = "ap-guangzhou-3"
  vpc_id             = dependency.vpc.outputs.vpc_id
  subnet_id          = dependency.vpc.outputs.private_subnet_ids["private-a"]
  security_groups    = [dependency.sg.outputs.security_group_id]
  password           = get_env("REDIS_PASSWORD")
  mem_size           = 4096
  redis_replicas_num = 1
}
