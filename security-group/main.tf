locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/security-group"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_security_group" "this" {
  name        = var.name
  description = var.description
  project_id  = var.project_id
  tags        = local.default_tags
}

resource "tencentcloud_security_group_rule_set" "this" {
  count = var.manage_rules ? 1 : 0

  security_group_id = tencentcloud_security_group.this.id

  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      action             = ingress.value.action
      protocol           = ingress.value.protocol
      port               = ingress.value.port
      cidr_block         = ingress.value.cidr_block
      ipv6_cidr_block    = ingress.value.ipv6_cidr_block
      source_security_id = ingress.value.source_security_id
      description        = ingress.value.description
    }
  }

  dynamic "egress" {
    for_each = var.egress_rules
    content {
      action             = egress.value.action
      protocol           = egress.value.protocol
      port               = egress.value.port
      cidr_block         = egress.value.cidr_block
      ipv6_cidr_block    = egress.value.ipv6_cidr_block
      source_security_id = egress.value.source_security_id
      description        = egress.value.description
    }
  }
}
