#!/usr/bin/env python3
"""Scaffold dns, cdn, waf, ses, tcr modules."""

from pathlib import Path
import importlib.util

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("p4", ROOT / "scripts" / "scaffold_modules_phase4a.py")
p4 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(p4)

PROVIDER = p4.PROVIDER
COMMON = p4.COMMON
write = p4.write
default_tags = p4.default_tags
ex_versions = p4.ex_versions
ex_region = p4.ex_region
scaffold_module = p4.scaffold_module


def dns() -> None:
    scaffold_module(
        "dns",
        "# DNS Module\n\nPublic DNSPod records and Private DNS zones/records.",
        '''
variable "dnspod_records" {
  type = map(object({
    domain      = string
    sub_domain  = optional(string, "@")
    record_type = string
    record_line = optional(string, "默认")
    value       = string
    ttl         = optional(number, 600)
    mx          = optional(number, null)
    status      = optional(string, "ENABLE")
    remark      = optional(string, null)
    weight      = optional(number, null)
  }))
  description = "Map of public DNSPod records"
  default     = {}
}

variable "private_zones" {
  type = map(object({
    domain               = string
    remark               = optional(string, "Managed by Terraform")
    dns_forward_status   = optional(string, "DISABLED")
    cname_speedup_status = optional(string, "ENABLED")
    vpc_bindings = optional(list(object({
      region      = string
      uniq_vpc_id = string
    })), [])
  }))
  description = "Map of private DNS zones"
  default     = {}
}

variable "private_records" {
  type = map(object({
    zone_key     = string
    sub_domain   = string
    record_type  = string
    record_value = string
    ttl          = optional(number, 300)
    weight       = optional(number, null)
    mx           = optional(number, null)
    status       = optional(string, "enabled")
  }))
  description = "Map of private DNS records (zone_key references private_zones)"
  default     = {}
}
''',
        '''
resource "tencentcloud_dnspod_record" "this" {
  for_each = var.dnspod_records

  domain      = each.value.domain
  sub_domain  = each.value.sub_domain
  record_type = each.value.record_type
  record_line = each.value.record_line
  value       = each.value.value
  ttl         = each.value.ttl
  mx          = each.value.mx
  status      = each.value.status
  remark      = each.value.remark
  weight      = each.value.weight
}

resource "tencentcloud_private_dns_zone" "this" {
  for_each = var.private_zones

  domain               = each.value.domain
  remark               = each.value.remark
  dns_forward_status   = each.value.dns_forward_status
  cname_speedup_status = each.value.cname_speedup_status
  tags                 = local.default_tags

  dynamic "vpc_set" {
    for_each = each.value.vpc_bindings
    content {
      region      = vpc_set.value.region
      uniq_vpc_id = vpc_set.value.uniq_vpc_id
    }
  }
}

resource "tencentcloud_private_dns_record" "this" {
  for_each = var.private_records

  zone_id      = tencentcloud_private_dns_zone.this[each.value.zone_key].id
  sub_domain   = each.value.sub_domain
  record_type  = each.value.record_type
  record_value = each.value.record_value
  ttl          = each.value.ttl
  weight       = each.value.weight
  mx           = each.value.mx
  status       = each.value.status
}
''',
        '''
output "dnspod_record_ids" {
  description = "Map of DNSPod record IDs"
  value       = { for k, v in tencentcloud_dnspod_record.this : k => v.id }
}

output "private_zone_ids" {
  description = "Map of private DNS zone IDs"
  value       = { for k, v in tencentcloud_private_dns_zone.this : k => v.id }
}

output "private_record_ids" {
  description = "Map of private DNS record IDs"
  value       = { for k, v in tencentcloud_private_dns_record.this : k => v.id }
}
''',
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "domain" { type = string }
variable "record_value" { type = string }
''',
            "main.tf": '''
module "dns" {
  source = "../.."

  dnspod_records = {
    www = {
      domain      = var.domain
      sub_domain  = "www"
      record_type = "A"
      value       = var.record_value
    }
  }

  project     = "examples"
  environment = "basic"
}
''',
            "outputs.tf": "output \"dnspod_record_ids\" { value = module.dns.dnspod_record_ids }\n",
            "README.md": "# DNS Basic Example (DNSPod)\n",
        },
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "private_domain" { type = string }
variable "vpc_id" { type = string }
variable "app_ip" { type = string }
''',
            "main.tf": '''
module "dns" {
  source = "../.."

  private_zones = {
    internal = {
      domain = var.private_domain
      vpc_bindings = [
        {
          region      = var.region
          uniq_vpc_id = var.vpc_id
        }
      ]
    }
  }

  private_records = {
    app = {
      zone_key     = "internal"
      sub_domain   = "app"
      record_type  = "A"
      record_value = var.app_ip
      status       = "enabled"
    }
  }

  project     = "examples"
  environment = "complete"
}
''',
            "outputs.tf": '''
output "private_zone_ids" { value = module.dns.private_zone_ids }
output "private_record_ids" { value = module.dns.private_record_ids }
''',
            "README.md": "# DNS Complete Example (Private DNS)\n",
        },
    )


def cdn() -> None:
    scaffold_module(
        "cdn",
        "# CDN Module\n\nTencent Cloud CDN acceleration domains.",
        '''
variable "domains" {
  type = map(object({
    domain                 = string
    service_type           = optional(string, "web")
    area                   = optional(string, "mainland")
    origin_type            = string
    origin_list            = list(string)
    origin_pull_protocol   = optional(string, "follow")
    https_switch           = optional(string, "off")
    http2_switch           = optional(string, "off")
    force_redirect_switch  = optional(string, "off")
    force_redirect_type    = optional(string, "https")
    range_origin_switch    = optional(string, "off")
  }))
  description = "Map of CDN domains"
}
''',
        '''
resource "tencentcloud_cdn_domain" "this" {
  for_each = var.domains

  domain       = each.value.domain
  service_type = each.value.service_type
  area         = each.value.area
  range_origin_switch = each.value.range_origin_switch

  origin {
    origin_type          = each.value.origin_type
    origin_list          = each.value.origin_list
    origin_pull_protocol = each.value.origin_pull_protocol
  }

  https_config {
    https_switch         = each.value.https_switch
    http2_switch         = each.value.http2_switch
    ocsp_stapling_switch = "off"
    spdy_switch          = "off"
    verify_client        = "off"

    force_redirect {
      switch               = each.value.force_redirect_switch
      redirect_type        = each.value.force_redirect_type
      redirect_status_code = 301
    }
  }

  tags = local.default_tags
}
''',
        '''
output "domain_ids" {
  description = "Map of CDN domain resource IDs"
  value       = { for k, v in tencentcloud_cdn_domain.this : k => v.id }
}

output "domains" {
  description = "Map of CDN domain names"
  value       = { for k, v in tencentcloud_cdn_domain.this : k => v.domain }
}
''',
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "domain" { type = string }
variable "origin_ip" { type = string }
''',
            "main.tf": '''
module "cdn" {
  source = "../.."

  domains = {
    web = {
      domain      = var.domain
      origin_type = "ip"
      origin_list = [var.origin_ip]
      area        = "mainland"
    }
  }

  project     = "examples"
  environment = "basic"
}
''',
            "outputs.tf": "output \"domain_ids\" { value = module.cdn.domain_ids }\n",
            "README.md": "# CDN Basic Example\n",
        },
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "domain" { type = string }
variable "origin_domain" { type = string }
''',
            "main.tf": '''
module "cdn" {
  source = "../.."

  domains = {
    web = {
      domain                = var.domain
      service_type          = "web"
      area                  = "overseas"
      origin_type           = "domain"
      origin_list           = [var.origin_domain]
      https_switch          = "off"
      force_redirect_switch = "off"
    }
  }

  project     = "examples"
  environment = "complete"
}
''',
            "outputs.tf": "output \"domains\" { value = module.cdn.domains }\n",
            "README.md": "# CDN Complete Example (overseas)\n",
        },
    )


def waf() -> None:
    scaffold_module(
        "waf",
        "# WAF Module\n\nWAF SaaS domain protection. Instance IDs are usually purchased in console first.",
        '''
variable "saas_domains" {
  type = map(object({
    instance_id       = string
    domain            = string
    upstream_type     = optional(number, 0)
    src_list          = optional(list(string), [])
    upstream_domain   = optional(string, null)
    load_balance      = optional(string, "0")
    weights           = optional(list(number), [])
    is_cdn            = optional(number, 0)
    https_rewrite     = optional(number, 0)
    status            = optional(number, 1)
    ports = list(object({
      port              = string
      protocol          = string
      upstream_port     = string
      upstream_protocol = string
    }))
  }))
  description = "Map of WAF SaaS domains"
}
''',
        '''
resource "tencentcloud_waf_saas_domain" "this" {
  for_each = var.saas_domains

  instance_id     = each.value.instance_id
  domain          = each.value.domain
  upstream_type   = each.value.upstream_type
  src_list        = length(each.value.src_list) > 0 ? each.value.src_list : null
  upstream_domain = each.value.upstream_domain
  load_balance    = each.value.load_balance
  weights         = length(each.value.weights) > 0 ? each.value.weights : null
  is_cdn          = each.value.is_cdn
  https_rewrite   = each.value.https_rewrite
  status          = each.value.status

  dynamic "ports" {
    for_each = each.value.ports
    content {
      port              = ports.value.port
      protocol          = ports.value.protocol
      upstream_port     = ports.value.upstream_port
      upstream_protocol = ports.value.upstream_protocol
    }
  }
}
''',
        '''
output "saas_domain_ids" {
  description = "Map of WAF SaaS domain resource IDs"
  value       = { for k, v in tencentcloud_waf_saas_domain.this : k => v.id }
}

output "domain_ids" {
  description = "Map of WAF domain IDs"
  value       = { for k, v in tencentcloud_waf_saas_domain.this : k => v.domain_id }
}
''',
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "waf_instance_id" { type = string }
variable "domain" { type = string }
variable "origin_ip" { type = string }
''',
            "main.tf": '''
module "waf" {
  source = "../.."

  saas_domains = {
    web = {
      instance_id = var.waf_instance_id
      domain      = var.domain
      src_list    = [var.origin_ip]
      ports = [
        {
          port              = "80"
          protocol          = "http"
          upstream_port     = "80"
          upstream_protocol = "http"
        }
      ]
    }
  }

  project     = "examples"
  environment = "basic"
}
''',
            "outputs.tf": "output \"saas_domain_ids\" { value = module.waf.saas_domain_ids }\n",
            "README.md": "# WAF Basic Example\n",
        },
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "waf_instance_id" { type = string }
variable "domain" { type = string }
variable "origin_ips" { type = list(string) }
''',
            "main.tf": '''
module "waf" {
  source = "../.."

  saas_domains = {
    web = {
      instance_id   = var.waf_instance_id
      domain        = var.domain
      src_list      = var.origin_ips
      load_balance  = "2"
      weights       = [50, 50]
      is_cdn        = 1
      https_rewrite = 1
      ports = [
        {
          port              = "80"
          protocol          = "http"
          upstream_port     = "80"
          upstream_protocol = "http"
        },
        {
          port              = "443"
          protocol          = "https"
          upstream_port     = "443"
          upstream_protocol = "https"
        }
      ]
    }
  }

  project     = "examples"
  environment = "complete"
}
''',
            "outputs.tf": "output \"domain_ids\" { value = module.waf.domain_ids }\n",
            "README.md": "# WAF Complete Example\n",
        },
    )


def ses() -> None:
    scaffold_module(
        "ses",
        "# SES Module\n\nSimple Email Service domains and sender addresses.",
        '''
variable "domains" {
  type = map(object({
    email_identity = string
    dkim_option    = optional(number, 1)
  }))
  description = "Map of SES sender domains"
  default     = {}
}

variable "email_addresses" {
  type = map(object({
    email_address     = string
    email_sender_name = optional(string, null)
    smtp_password     = optional(string, null)
  }))
  description = "Map of SES sender email addresses"
  default     = {}
}
''',
        '''
resource "tencentcloud_ses_domain" "this" {
  for_each = var.domains

  email_identity = each.value.email_identity
  dkim_option    = each.value.dkim_option

  dynamic "tag_list" {
    for_each = local.default_tags
    content {
      tag_key   = tag_list.key
      tag_value = tag_list.value
    }
  }
}

resource "tencentcloud_ses_email_address" "this" {
  for_each = var.email_addresses

  email_address     = each.value.email_address
  email_sender_name = each.value.email_sender_name
  smtp_password     = each.value.smtp_password
}
''',
        '''
output "domain_ids" {
  description = "Map of SES domain IDs"
  value       = { for k, v in tencentcloud_ses_domain.this : k => v.id }
}

output "domain_attributes" {
  description = "DNS records required to verify SES domains"
  value       = { for k, v in tencentcloud_ses_domain.this : k => v.attributes }
}

output "email_address_ids" {
  description = "Map of SES email address IDs"
  value       = { for k, v in tencentcloud_ses_email_address.this : k => v.id }
}
''',
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "email_identity" { type = string }
''',
            "main.tf": '''
module "ses" {
  source = "../.."

  domains = {
    mail = {
      email_identity = var.email_identity
      dkim_option    = 1
    }
  }

  project     = "examples"
  environment = "basic"
}
''',
            "outputs.tf": '''
output "domain_ids" { value = module.ses.domain_ids }
output "domain_attributes" { value = module.ses.domain_attributes }
''',
            "README.md": "# SES Basic Example\n",
        },
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "email_identity" { type = string }
variable "email_address" { type = string }
variable "smtp_password" {
  type      = string
  sensitive = true
  default   = null
}
''',
            "main.tf": '''
module "ses" {
  source = "../.."

  domains = {
    mail = {
      email_identity = var.email_identity
    }
  }

  email_addresses = {
    noreply = {
      email_address     = var.email_address
      email_sender_name = "noreply"
      smtp_password     = var.smtp_password
    }
  }

  project     = "examples"
  environment = "complete"
}
''',
            "outputs.tf": '''
output "domain_ids" { value = module.ses.domain_ids }
output "email_address_ids" { value = module.ses.email_address_ids }
''',
            "README.md": "# SES Complete Example\n",
        },
    )


def tcr() -> None:
    scaffold_module(
        "tcr",
        "# TCR Module\n\nTencent Container Registry (container image repository for CI/CD).",
        '''
variable "name" {
  type        = string
  description = "TCR instance name"
}

variable "instance_type" {
  type        = string
  description = "basic / standard / premium"
  default     = "basic"

  validation {
    condition     = contains(["basic", "standard", "premium"], var.instance_type)
    error_message = "instance_type must be basic, standard, or premium."
  }
}

variable "open_public_operation" {
  type        = bool
  description = "Enable public network access"
  default     = false
}

variable "security_policies" {
  type = list(object({
    cidr_block  = string
    description = optional(string, "")
  }))
  description = "Public access allowlist when open_public_operation is true"
  default     = []
}

variable "namespaces" {
  type = map(object({
    is_public    = optional(bool, false)
    is_auto_scan = optional(bool, false)
    is_prevent_vul = optional(bool, false)
    severity     = optional(string, "medium")
  }))
  description = "Map of TCR namespaces"
  default     = {}
}

variable "repositories" {
  type = map(object({
    namespace_key = string
    brief_desc    = optional(string, "")
    description   = optional(string, "Managed by Terraform")
  }))
  description = "Map of TCR repositories"
  default     = {}
}
''',
        '''
resource "tencentcloud_tcr_instance" "this" {
  name                  = var.name
  instance_type         = var.instance_type
  open_public_operation = var.open_public_operation
  tags                  = local.default_tags

  dynamic "security_policy" {
    for_each = var.open_public_operation ? var.security_policies : []
    content {
      cidr_block  = security_policy.value.cidr_block
      description = security_policy.value.description
    }
  }
}

resource "tencentcloud_tcr_namespace" "this" {
  for_each = var.namespaces

  instance_id    = tencentcloud_tcr_instance.this.id
  name           = each.key
  is_public      = each.value.is_public
  is_auto_scan   = each.value.is_auto_scan
  is_prevent_vul = each.value.is_prevent_vul
  severity       = each.value.severity
}

resource "tencentcloud_tcr_repository" "this" {
  for_each = var.repositories

  instance_id = tencentcloud_tcr_instance.this.id
  namespace_name = tencentcloud_tcr_namespace.this[each.value.namespace_key].name
  name        = each.key
  brief_desc  = each.value.brief_desc
  description = each.value.description
}
''',
        '''
output "instance_id" {
  description = "TCR instance ID"
  value       = tencentcloud_tcr_instance.this.id
}

output "public_domain" {
  description = "TCR public domain"
  value       = tencentcloud_tcr_instance.this.public_domain
}

output "internal_endpoint" {
  description = "TCR internal endpoint"
  value       = try(tencentcloud_tcr_instance.this.internal_end_point, null)
}

output "namespace_ids" {
  description = "Map of namespace IDs/names"
  value       = { for k, v in tencentcloud_tcr_namespace.this : k => v.id }
}

output "repository_ids" {
  description = "Map of repository IDs"
  value       = { for k, v in tencentcloud_tcr_repository.this : k => v.id }
}
''',
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region(),
            "main.tf": '''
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
''',
            "outputs.tf": "output \"instance_id\" { value = module.tcr.instance_id }\n",
            "README.md": "# TCR Basic Example\n",
        },
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "admin_cidr" {
  type = string
}
''',
            "main.tf": '''
module "tcr" {
  source = "../.."

  name                  = "completetcr"
  instance_type         = "standard"
  open_public_operation = true
  security_policies = [
    {
      cidr_block  = var.admin_cidr
      description = "CI runners"
    }
  ]
  namespaces = {
    app = {
      is_public      = false
      is_auto_scan   = true
      is_prevent_vul = true
      severity       = "high"
    }
  }
  repositories = {
    api = {
      namespace_key = "app"
      description  = "API image"
    }
  }
  project     = "examples"
  environment = "complete"
}
''',
            "outputs.tf": '''
output "instance_id" { value = module.tcr.instance_id }
output "public_domain" { value = module.tcr.public_domain }
output "repository_ids" { value = module.tcr.repository_ids }
''',
            "README.md": "# TCR Complete Example\n",
        },
    )


if __name__ == "__main__":
    dns()
    cdn()
    waf()
    ses()
    tcr()
    print("phase4b done")
