include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}//apm"
}

inputs = {
  name           = "prod-apm"
  description    = "Production APM"
  trace_duration = 30
}
