include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}//monitor"
}

inputs = {
  alarm_policies = {
    mysql-cpu = {
      policy_name = "prod-mysql-cpu"
      namespace   = "cdb_detail"
      conditions = [{
        metric_name     = "CpuUseRate"
        operator        = "gt"
        value           = "80"
        period          = 60
        continue_period = 5
      }]
    }
    redis-mem = {
      policy_name = "prod-redis-mem"
      namespace   = "redis_instance"
      conditions = [{
        metric_name = "MemUtil"
        operator    = "gt"
        value       = "85"
      }]
    }
  }
}
