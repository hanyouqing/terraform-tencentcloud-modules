include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}//monitor"
}

inputs = {
  alarm_policies = {
    cvm-cpu = {
      policy_name = "basic-cvm-cpu"
      namespace   = "cvm_device"
      conditions = [{
        metric_name = "CpuUsage"
        operator    = "gt"
        value       = "80"
      }]
    }
  }
}
