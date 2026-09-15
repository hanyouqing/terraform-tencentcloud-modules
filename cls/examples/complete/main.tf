module "cls" {
  source = "../.."

  logsets = {
    prod = {
      logset_name = "complete-prod"
    }
  }

  topics = {
    app = {
      logset_key           = "prod"
      topic_name           = "app"
      auto_split           = true
      max_split_partitions = 50
      period               = 30
      storage_type         = "hot"
    }
    audit = {
      logset_key   = "prod"
      topic_name   = "audit"
      period       = 90
      storage_type = "cold"
    }
  }

  project     = "examples"
  environment = "complete"
}
