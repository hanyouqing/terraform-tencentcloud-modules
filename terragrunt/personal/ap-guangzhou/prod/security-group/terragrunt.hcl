include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "envcommon" {
  path   = "${dirname(find_in_parent_folders("root.hcl"))}/_envcommon/security-group.hcl"
  expose = true
}

inputs = {
  name = "prod-default-sg"
}
