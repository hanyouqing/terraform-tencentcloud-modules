module "dns" {
  source = "../.."

  dnspod_records = {
    www = {
      domain      = var.domain
      sub_domain  = "www"
      record_type = "A"
      value       = var.record_value
    }
  }

  project     = "examples"
  environment = "basic"
}
