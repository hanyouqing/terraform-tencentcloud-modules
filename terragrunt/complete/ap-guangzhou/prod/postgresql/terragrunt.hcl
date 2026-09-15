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
  source = "${get_repo_root()}//postgresql"
}

inputs = {
  name              = "prod-pg"
  availability_zone = "ap-guangzhou-3"
  vpc_id            = dependency.vpc.outputs.vpc_id
  subnet_id         = dependency.vpc.outputs.private_subnet_ids["private-a"]
  security_groups   = [dependency.sg.outputs.security_group_id]
  root_password     = get_env("PG_ROOT_PASSWORD")
  cpu               = 4
  memory            = 8
  storage           = 200
}
