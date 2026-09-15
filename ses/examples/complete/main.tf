module "ses" {
  source = "../.."

  domains = {
    mail = {
      email_identity = var.email_identity
    }
  }

  email_addresses = {
    noreply = {
      email_address     = var.email_address
      email_sender_name = "noreply"
      smtp_password     = var.smtp_password
    }
  }

  project     = "examples"
  environment = "complete"
}
