include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "vpc" {
  config_path = "../vpc"
}

terraform {
  source = "${get_repo_root()}//security-group"
}

inputs = {
  name        = "basic-db-sg"
  description = "MySQL / Redis"
  ingress_rules = [
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "3306"
      cidr_block  = "10.40.0.0/16"
      description = "MySQL"
    },
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "6379"
      cidr_block  = "10.40.0.0/16"
      description = "Redis"
    }
  ]
}
