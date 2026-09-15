module "web_sg" {
  source = "../.."

  name        = "basic-web-sg"
  description = "Basic web security group"
  project     = "examples"
  environment = "basic"

  ingress_rules = [
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "22"
      cidr_block  = var.allowed_ssh_cidr
      description = "SSH from admin"
    },
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "443"
      cidr_block  = "0.0.0.0/0"
      description = "HTTPS"
    }
  ]
}
