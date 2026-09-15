module "app_sg" {
  source = "../.."

  name        = "complete-app-sg"
  description = "App tier SG"
  project     = "examples"
  environment = "complete"

  ingress_rules = [
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "8080"
      cidr_block  = "10.0.0.0/8"
      description = "App from private networks"
    }
  ]
}

module "db_sg" {
  source = "../.."

  name        = "complete-db-sg"
  description = "DB tier SG"
  project     = "examples"
  environment = "complete"

  ingress_rules = [
    {
      action             = "ACCEPT"
      protocol           = "TCP"
      port               = "3306"
      source_security_id = module.app_sg.security_group_id
      description        = "MySQL from app SG"
    }
  ]
}
