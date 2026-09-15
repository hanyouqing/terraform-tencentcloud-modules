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
  source = "${get_repo_root()}//mysql"
}

inputs = {
  instance_name     = "prod-mysql"
  availability_zone = "ap-guangzhou-3"
  first_slave_zone  = "ap-guangzhou-4"
  vpc_id            = dependency.vpc.outputs.vpc_id
  subnet_id         = dependency.vpc.outputs.private_subnet_ids["private-a"]
  security_groups   = [dependency.sg.outputs.security_group_id]
  root_password     = get_env("MYSQL_ROOT_PASSWORD")
  slave_deploy_mode = 1
  destroy_protect   = "on"
  mem_size          = 8000
  volume_size       = 500
}
