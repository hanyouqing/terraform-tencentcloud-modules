include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}//security-group"
}

inputs = {
  name        = "prod-data-sg"
  description = "Data tier"
  ingress_rules = [
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "3306"
      cidr_block  = "10.50.0.0/16"
      description = "MySQL"
    },
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "5432"
      cidr_block  = "10.50.0.0/16"
      description = "PostgreSQL"
    },
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "6379"
      cidr_block  = "10.50.0.0/16"
      description = "Redis"
    },
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "9200"
      cidr_block  = "10.50.0.0/16"
      description = "ES"
    },
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "9092"
      cidr_block  = "10.50.0.0/16"
      description = "CKafka"
    }
  ]
}
