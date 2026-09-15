include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "vpc" {
  config_path = "../vpc"
}

terraform {
  source = "${get_repo_root()}//clickhouse"
}

inputs = {
  instance_name       = "prod-ch"
  zone                = "ap-guangzhou-3"
  vpc_id              = dependency.vpc.outputs.vpc_id
  subnet_id           = dependency.vpc.outputs.private_subnet_ids["private-a"]
  ck_default_user_pwd = get_env("CLICKHOUSE_PASSWORD")
  ha_flag             = true
  data_spec = {
    spec_name = "SCH6"
    count     = 2
    disk_size = 500
  }
  common_spec = {
    spec_name = "SCH6"
    count     = 3
    disk_size = 300
  }
}
