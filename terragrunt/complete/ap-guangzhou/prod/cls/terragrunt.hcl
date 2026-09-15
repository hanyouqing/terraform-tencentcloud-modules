include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}//cls"
}

inputs = {
  logsets = {
    app = { logset_name = "prod-app" }
  }
  topics = {
    access = {
      logset_key      = "app"
      topic_name      = "access"
      partition_count = 2
      period          = 30
    }
  }
}
