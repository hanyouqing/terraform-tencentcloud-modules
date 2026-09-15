include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}//dlc"
}

inputs = {
  data_engine_name = "prod-dlc"
  engine_type      = "spark"
  cluster_type     = "spark_cu"
  size             = 64
  min_clusters     = 1
  max_clusters     = 3
  auto_resume      = true
}
