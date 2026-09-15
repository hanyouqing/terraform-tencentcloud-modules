module "monitor" {
  source = "../.."

  notice_name     = "complete-ops-notice"
  notice_user_ids = var.notice_user_ids
  notice_channels = ["EMAIL", "SMS"]

  alarm_policies = {
    cvm_cpu = {
      policy_name = "complete-cvm-cpu"
      namespace   = "cvm_device"
      conditions = [
        {
          metric_name     = "CpuUsage"
          operator        = "gt"
          value           = "85"
          continue_period = 3
        }
      ]
    }
  }

  project     = "examples"
  environment = "complete"
}
