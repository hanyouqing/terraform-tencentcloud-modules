include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "account" {
  path   = find_in_parent_folders("account.hcl")
  expose = true
}

include "region" {
  path   = find_in_parent_folders("region.hcl")
  expose = true
}

terraform {
  source = "${get_repo_root()}//landing-zone"
}

inputs = {
  # Required: export TENCENTCLOUD_ORG_ROOT_NODE_ID=<org root node id>
  root_node_id        = tonumber(get_env("TENCENTCLOUD_ORG_ROOT_NODE_ID"))
  enable_baseline_scp = true
  project             = "landing-zone"
  environment         = "management"
}
