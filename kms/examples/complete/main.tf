module "kms" {
  source = "../.."

  keys = {
    app = {
      alias            = "complete-app-cmk"
      rotation_enabled = true
      description      = "App encryption key"
    }
  }

  secrets = {
    app = {
      secret_name   = "complete-db-password"
      secret_string = var.db_password
    }
  }

  project     = "examples"
  environment = "complete"
}
