module "cos" {
  source = "../.."

  buckets = {
    logs = {
      bucket            = "tf-basic-logs-${var.app_id}"
      acl               = "private"
      versioning_enable = true
    }
  }

  project     = "examples"
  environment = "basic"
}
