module "tcr" {
  source = "../.."

  name          = "basictcr"
  instance_type = "basic"
  namespaces = {
    app = {
      is_public = false
    }
  }
  project     = "examples"
  environment = "basic"
}
