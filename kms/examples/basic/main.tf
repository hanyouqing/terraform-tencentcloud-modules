module "kms" {
  source = "../.."

  keys = {
    app = {
      alias            = "basic-app-cmk"
      rotation_enabled = true
    }
  }

  project     = "examples"
  environment = "basic"
}
