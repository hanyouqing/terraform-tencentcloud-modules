include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "envcommon" {
  path   = "${dirname(find_in_parent_folders("root.hcl"))}/_envcommon/cvm.hcl"
  expose = true
}

inputs = {
  instance_name    = "prod-cvm"
  instance_type    = "S5.LARGE8"
  system_disk_type = "CLOUD_SSD"
  system_disk_size = 100
}
