include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}//oceanus"
}

inputs = {
  work_space_id = get_env("OCEANUS_WORK_SPACE_ID")
  folders = {
    prod = { folder_name = "prod-jobs" }
  }
  jobs = {
    orders = {
      name          = "prod-orders-sql"
      job_type      = 1
      cluster_type  = tonumber(get_env("OCEANUS_CLUSTER_TYPE", "1"))
      cluster_id    = get_env("OCEANUS_CLUSTER_ID", null)
      cu_mem        = 8
      folder_key    = "prod"
      flink_version = "Flink-1.16"
    }
  }
}
