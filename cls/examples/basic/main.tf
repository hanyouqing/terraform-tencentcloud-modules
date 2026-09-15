module "cls" {
  source = "../.."

  logsets = {
    app = {
      logset_name = "basic-app"
    }
  }

  topics = {
    access = {
      logset_key = "app"
      topic_name = "access"
      period     = 7
    }
  }

  project     = "examples"
  environment = "basic"
}
