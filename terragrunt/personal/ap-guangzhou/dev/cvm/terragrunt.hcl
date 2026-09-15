include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "envcommon" {
  path   = "${dirname(find_in_parent_folders("root.hcl"))}/_envcommon/cvm.hcl"
  expose = true
}

inputs = {
  instance_name = "dev-cvm"
  instance_type = "S5.MEDIUM4"
}
