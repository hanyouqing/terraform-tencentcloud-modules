include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "vpc" {
  config_path = "../vpc"
}

terraform {
  source = "${get_repo_root()}//elasticsearch"
}

inputs = {
  instance_name       = "prod-es"
  availability_zone   = "ap-guangzhou-3"
  vpc_id              = dependency.vpc.outputs.vpc_id
  subnet_id           = dependency.vpc.outputs.private_subnet_ids["private-a"]
  password            = get_env("ES_PASSWORD")
  license_type        = "basic"
  basic_security_type = 2
  acl_white_list      = ["10.50.0.0/16"]
  web_node = {
    node_num  = 1
    node_type = "ES.S1.MEDIUM4"
  }
  node_info_list = [{
    node_num  = 3
    node_type = "ES.S1.LARGE16"
    type      = "hotData"
    disk_size = 200
    disk_type = "CLOUD_SSD"
    encrypt   = true
  }]
}
