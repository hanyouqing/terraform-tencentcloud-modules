terraform {
  source = "${get_repo_root()}//security-group"
}

inputs = {
  name        = "tg-default-sg"
  description = "Default SG managed by Terragrunt"
  ingress_rules = []
}
