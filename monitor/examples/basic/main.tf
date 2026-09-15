module "monitor" {
  source = "../.."

  alarm_policies = {
    cvm_cpu = {
      policy_name = "basic-cvm-cpu"
      namespace   = "cvm_device"
      conditions = [
        {
          metric_name = "CpuUsage"
          operator    = "gt"
          value       = "80"
        }
      ]
    }
  }

  project     = "examples"
  environment = "basic"
}
