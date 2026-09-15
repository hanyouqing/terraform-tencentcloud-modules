terraform {
  source = "${get_repo_root()}//cos"
}

locals {
  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  app_id       = local.account_vars.locals.app_id
}

inputs = {
  buckets = {
    tfstate = {
      bucket            = "tg-app-data-${local.app_id}"
      acl               = "private"
      versioning_enable = true
    }
  }
}
