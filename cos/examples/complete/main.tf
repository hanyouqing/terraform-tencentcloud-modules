module "cos" {
  source = "../.."

  buckets = {
    data = {
      bucket            = "tf-complete-data-${var.app_id}"
      acl               = "private"
      versioning_enable = true
      multi_az          = true
      lifecycle_rules = [
        {
          id              = "archive-old"
          filter_prefix   = "logs/"
          expiration_days = 365
          transition = [
            {
              days          = 30
              storage_class = "STANDARD_IA"
            }
          ]
          noncurrent_version_expiration_days = 90
        }
      ]
    }
  }

  project     = "examples"
  environment = "complete"
}
