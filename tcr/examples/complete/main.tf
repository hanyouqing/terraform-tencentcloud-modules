module "tcr" {
  source = "../.."

  name                  = "completetcr"
  instance_type         = "standard"
  open_public_operation = true
  security_policies = [
    {
      cidr_block  = var.admin_cidr
      description = "CI runners"
    }
  ]
  namespaces = {
    app = {
      is_public      = false
      is_auto_scan   = true
      is_prevent_vul = true
      severity       = "high"
    }
  }
  repositories = {
    api = {
      namespace_key = "app"
      description   = "API image"
    }
  }
  project     = "examples"
  environment = "complete"
}
