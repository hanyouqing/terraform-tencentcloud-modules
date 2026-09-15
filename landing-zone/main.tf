locals {
  default_scp = jsonencode({
    version = "2.0"
    statement = [
      {
        effect = "deny"
        action = [
          "cam:DeleteUser",
          "cam:DeleteRole",
          "organization:QuitOrganization",
        ]
        resource = ["*"]
      }
    ]
  })

  manage_policies = var.enable_baseline_scp ? {
    baseline-guardrail = {
      name        = "LandingZoneBaseline"
      description = "Baseline SCP for workload OUs"
      type        = "SERVICE_CONTROL_POLICY"
      content     = coalesce(var.baseline_scp_content, local.default_scp)
    }
  } : {}

  policy_targets = var.enable_baseline_scp ? {
    workloads-baseline = {
      policy_key  = "baseline-guardrail"
      target_type = "NODE"
      node_key    = var.workloads_node_key
    }
  } : {}
}

module "organization" {
  source = "../organization"

  root_node_id                = var.root_node_id
  nodes                       = var.nodes
  members                     = var.create_members
  invited_members             = var.invited_members
  identities                  = var.identities
  manage_policies             = local.manage_policies
  policy_targets              = local.policy_targets
  member_identity_attachments = var.member_identity_attachments
  project                     = var.project
  environment                 = var.environment
  tags                        = var.tags
}
