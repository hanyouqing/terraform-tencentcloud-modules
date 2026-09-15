include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "envcommon" {
  path   = "${dirname(find_in_parent_folders("root.hcl"))}/_envcommon/security-group.hcl"
  expose = true
}

inputs = {
  name = "dev-default-sg"
  ingress_rules = [
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "22"
      cidr_block  = get_env("TG_ADMIN_CIDR", "10.0.0.0/8")
      description = "SSH from admin CIDR"
    }
  ]
}
