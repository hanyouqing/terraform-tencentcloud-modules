include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "vpc" {
  config_path = "../vpc"
}

terraform {
  source = "${get_repo_root()}//ckafka"
}

inputs = {
  instance_name      = "prod-ckafka"
  zone_id            = tonumber(get_env("CKAFKA_ZONE_ID", "100003"))
  zone_ids           = [tonumber(get_env("CKAFKA_ZONE_ID", "100003")), tonumber(get_env("CKAFKA_ZONE_ID_B", "100004"))]
  multi_zone_flag    = true
  vpc_id             = dependency.vpc.outputs.vpc_id
  subnet_id          = dependency.vpc.outputs.private_subnet_ids["private-a"]
  band_width         = 100
  disk_size          = 500
  disk_type          = "CLOUD_SSD"
  msg_retention_time = 4320
  topics = {
    orders = { partition_num = 12, replica_num = 3, retention = 10080 }
    audit  = { partition_num = 6, replica_num = 3, retention = 20160 }
  }
}
