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
  source = "${get_repo_root()}//emr"
}

inputs = {
  instance_name     = "prod-emr"
  availability_zone = "ap-guangzhou-3"
  vpc_id            = dependency.vpc.outputs.vpc_id
  subnet_id         = dependency.vpc.outputs.private_subnet_ids["private-a"]
  security_group_id = dependency.sg.outputs.security_group_id
  password          = get_env("EMR_PASSWORD")
  softwares = [
    "zookeeper-3.6.1",
    "hadoop-3.2.2",
    "spark-3.2.2",
  ]
  master_count = 1
  core_count   = 3
  node_spec = {
    mem_size  = 16384
    cpu       = 8
    disk_size = 200
    disk_type = "CLOUD_SSD"
    spec      = "CVM.S5"
  }
}
