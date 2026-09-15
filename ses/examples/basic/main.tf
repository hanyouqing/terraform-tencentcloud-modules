module "ses" {
  source = "../.."

  domains = {
    mail = {
      email_identity = var.email_identity
      dkim_option    = 1
    }
  }

  project     = "examples"
  environment = "basic"
}
