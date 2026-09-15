#!/usr/bin/env python3
"""Scaffold missing enterprise modules: lighthouse, bastion, ccn, dc, dns, cdn, waf, ses, tcr."""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROVIDER = """terraform {
  required_version = ">= 1.14.2"

  required_providers {
    tencentcloud = {
      source  = "tencentcloudstack/tencentcloud"
      version = "~> 1.83"
    }
  }
}
"""

COMMON = '''
variable "project" {
  type        = string
  description = "Project name for tagging"
  default     = "tencentcloud-modules"
}

variable "environment" {
  type        = string
  description = "Environment name for tagging"
  default     = "development"
}

variable "tags" {
  type        = map(string)
  description = "Additional tags"
  default     = {}
}
'''


def write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content.lstrip("\n") if content.startswith("\n") else content)
    print("wrote", path.relative_to(ROOT))


def default_tags(module: str) -> str:
    return f'''locals {{
  default_tags = merge(
    {{
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/{module}"
      Project     = var.project
      Environment = var.environment
    }},
    var.tags
  )
}}
'''


def ex_versions() -> str:
    return PROVIDER + '''
provider "tencentcloud" {
  region = var.region
}
'''


def ex_region() -> str:
    return '''
variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}
'''


def scaffold_module(name: str, readme: str, variables: str, main: str, outputs: str, basic: dict, complete: dict) -> None:
    m = ROOT / name
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", variables + COMMON)
    write(m / "main.tf", default_tags(name) + main)
    write(m / "outputs.tf", outputs)
    write(m / "README.md", readme + "\n\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n")
    for kind, files in (("basic", basic), ("complete", complete)):
        for fname, content in files.items():
            write(m / "examples" / kind / fname, content)


def lighthouse() -> None:
    scaffold_module(
        "lighthouse",
        "# Lighthouse Module\n\nTencent Cloud Lighthouse (轻量应用服务器) instances with optional firewall template.",
        '''
variable "instances" {
  type = map(object({
    instance_name        = string
    bundle_id            = string
    blueprint_id         = string
    zone                 = optional(string, null)
    period               = optional(number, 1)
    renew_flag           = optional(string, "NOTIFY_AND_MANUAL_RENEW")
    firewall_template_id = optional(string, null)
  }))
  description = "Map of Lighthouse instances"
}

variable "create_firewall_template" {
  type        = bool
  description = "Create an empty firewall template and attach to instances without an explicit template"
  default     = true
}

variable "firewall_template_name" {
  type        = string
  description = "Firewall template name"
  default     = "tf-lighthouse-fw"
}
''',
        '''
resource "tencentcloud_lighthouse_firewall_template" "this" {
  count = var.create_firewall_template ? 1 : 0

  template_name = var.firewall_template_name
}

resource "tencentcloud_lighthouse_instance" "this" {
  for_each = var.instances

  instance_name        = each.value.instance_name
  bundle_id            = each.value.bundle_id
  blueprint_id         = each.value.blueprint_id
  zone                 = each.value.zone
  period               = each.value.period
  renew_flag           = each.value.renew_flag
  firewall_template_id = coalesce(
    each.value.firewall_template_id,
    try(tencentcloud_lighthouse_firewall_template.this[0].id, null)
  )
}
''',
        '''
output "instance_ids" {
  description = "Map of Lighthouse instance IDs"
  value       = { for k, v in tencentcloud_lighthouse_instance.this : k => v.id }
}

output "public_addresses" {
  description = "Map of public addresses"
  value       = { for k, v in tencentcloud_lighthouse_instance.this : k => v.public_addresses }
}

output "private_addresses" {
  description = "Map of private addresses"
  value       = { for k, v in tencentcloud_lighthouse_instance.this : k => v.private_addresses }
}

output "firewall_template_id" {
  description = "Firewall template ID"
  value       = try(tencentcloud_lighthouse_firewall_template.this[0].id, null)
}
''',
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "bundle_id" { type = string }
variable "blueprint_id" { type = string }
variable "zone" {
  type    = string
  default = "ap-guangzhou-3"
}
''',
            "main.tf": '''
module "lighthouse" {
  source = "../.."

  instances = {
    web = {
      instance_name = "basic-lh"
      bundle_id     = var.bundle_id
      blueprint_id  = var.blueprint_id
      zone          = var.zone
    }
  }

  project     = "examples"
  environment = "basic"
}
''',
            "outputs.tf": "output \"instance_ids\" { value = module.lighthouse.instance_ids }\n",
            "README.md": "# Lighthouse Basic Example\n",
        },
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "bundle_id" { type = string }
variable "blueprint_id" { type = string }
variable "zone" {
  type    = string
  default = "ap-guangzhou-3"
}
''',
            "main.tf": '''
module "lighthouse" {
  source = "../.."

  firewall_template_name = "complete-lh-fw"
  instances = {
    app = {
      instance_name = "complete-lh"
      bundle_id     = var.bundle_id
      blueprint_id  = var.blueprint_id
      zone          = var.zone
      period        = 1
      renew_flag    = "NOTIFY_AND_AUTO_RENEW"
    }
  }

  project     = "examples"
  environment = "complete"
}
''',
            "outputs.tf": '''
output "instance_ids" { value = module.lighthouse.instance_ids }
output "public_addresses" { value = module.lighthouse.public_addresses }
''',
            "README.md": "# Lighthouse Complete Example\n",
        },
    )


def bastion() -> None:
    scaffold_module(
        "bastion",
        "# Bastion Module\n\nTencent Cloud Bastion Host / DASB (堡垒机) SaaS resource.",
        '''
variable "deploy_region" {
  type        = string
  description = "Deploy region"
}

variable "deploy_zone" {
  type        = string
  description = "Deploy availability zone"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "vpc_cidr_block" {
  type        = string
  description = "VPC CIDR that requires service activation"
}

variable "cidr_block" {
  type        = string
  description = "Subnet CIDR that requires service activation"
}

variable "resource_edition" {
  type        = string
  description = "standard or pro"
  default     = "standard"

  validation {
    condition     = contains(["standard", "pro"], var.resource_edition)
    error_message = "resource_edition must be standard or pro."
  }
}

variable "resource_node" {
  type        = number
  description = "Number of resource nodes"
  default     = 50
}

variable "time_span" {
  type        = number
  description = "Billing duration (months)"
  default     = 1
}

variable "time_unit" {
  type        = string
  description = "Billing unit (only m supported)"
  default     = "m"
}

variable "auto_renew_flag" {
  type        = number
  description = "1 = auto renew, 0 = not"
  default     = 1
}

variable "package_bandwidth" {
  type        = number
  description = "Bandwidth expansion packets (integer multiple of 4)"
  default     = 0
}
''',
        '''
resource "tencentcloud_dasb_resource" "this" {
  deploy_region     = var.deploy_region
  deploy_zone       = var.deploy_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  vpc_cidr_block    = var.vpc_cidr_block
  cidr_block        = var.cidr_block
  resource_edition  = var.resource_edition
  resource_node     = var.resource_node
  time_unit         = var.time_unit
  time_span         = var.time_span
  auto_renew_flag   = var.auto_renew_flag
  package_bandwidth = var.package_bandwidth > 0 ? var.package_bandwidth : null
}
''',
        '''
output "resource_id" {
  description = "Bastion / DASB resource ID"
  value       = tencentcloud_dasb_resource.this.id
}
''',
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "deploy_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "vpc_cidr_block" { type = string }
variable "cidr_block" { type = string }
''',
            "main.tf": '''
module "bastion" {
  source = "../.."

  deploy_region    = var.region
  deploy_zone      = var.deploy_zone
  vpc_id           = var.vpc_id
  subnet_id        = var.subnet_id
  vpc_cidr_block   = var.vpc_cidr_block
  cidr_block       = var.cidr_block
  resource_edition = "standard"
  resource_node    = 50
  project          = "examples"
  environment      = "basic"
}
''',
            "outputs.tf": "output \"resource_id\" { value = module.bastion.resource_id }\n",
            "README.md": "# Bastion Basic Example\n",
        },
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "deploy_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "vpc_cidr_block" { type = string }
variable "cidr_block" { type = string }
''',
            "main.tf": '''
module "bastion" {
  source = "../.."

  deploy_region     = var.region
  deploy_zone       = var.deploy_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  vpc_cidr_block    = var.vpc_cidr_block
  cidr_block        = var.cidr_block
  resource_edition  = "pro"
  resource_node     = 100
  package_bandwidth = 4
  project           = "examples"
  environment       = "complete"
}
''',
            "outputs.tf": "output \"resource_id\" { value = module.bastion.resource_id }\n",
            "README.md": "# Bastion Complete Example\n",
        },
    )


def ccn() -> None:
    scaffold_module(
        "ccn",
        "# CCN Module\n\nCloud Connect Network (高速通道) instance and VPC/DC attachments.",
        '''
variable "name" {
  type        = string
  description = "CCN name"
}

variable "description" {
  type        = string
  description = "CCN description"
  default     = "Managed by Terraform"
}

variable "qos" {
  type        = string
  description = "PT / AU / AG"
  default     = "AG"
}

variable "charge_type" {
  type        = string
  description = "PREPAID or POSTPAID"
  default     = "POSTPAID"
}

variable "bandwidth_limit_type" {
  type        = string
  description = "INTER_REGION_LIMIT or OUTER_REGION_LIMIT"
  default     = "INTER_REGION_LIMIT"
}

variable "route_ecmp_flag" {
  type        = bool
  description = "Enable ECMP routes"
  default     = false
}

variable "attachments" {
  type = map(object({
    instance_id     = string
    instance_type   = string
    instance_region = string
    description     = optional(string, null)
    ccn_uin         = optional(string, null)
    route_table_id  = optional(string, null)
  }))
  description = "Map of CCN attachments (VPC / DIRECTCONNECT / BMVPC / VPNGW)"
  default     = {}
}
''',
        '''
resource "tencentcloud_ccn" "this" {
  name                 = var.name
  description          = var.description
  qos                  = var.qos
  charge_type          = var.charge_type
  bandwidth_limit_type = var.bandwidth_limit_type
  route_ecmp_flag      = var.route_ecmp_flag
  route_overlap_flag   = true
  tags                 = local.default_tags
}

resource "tencentcloud_ccn_attachment_v2" "this" {
  for_each = var.attachments

  ccn_id          = tencentcloud_ccn.this.id
  instance_id     = each.value.instance_id
  instance_type   = each.value.instance_type
  instance_region = each.value.instance_region
  description     = each.value.description
  ccn_uin         = each.value.ccn_uin
  route_table_id  = each.value.route_table_id
}
''',
        '''
output "ccn_id" {
  description = "CCN ID"
  value       = tencentcloud_ccn.this.id
}

output "attachment_ids" {
  description = "Map of attachment IDs"
  value       = { for k, v in tencentcloud_ccn_attachment_v2.this : k => v.id }
}

output "state" {
  description = "CCN state"
  value       = tencentcloud_ccn.this.state
}
''',
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region(),
            "main.tf": '''
module "ccn" {
  source = "../.."

  name        = "basic-ccn"
  charge_type = "POSTPAID"
  project     = "examples"
  environment = "basic"
}
''',
            "outputs.tf": "output \"ccn_id\" { value = module.ccn.ccn_id }\n",
            "README.md": "# CCN Basic Example\n",
        },
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "vpc_id" { type = string }
''',
            "main.tf": '''
module "ccn" {
  source = "../.."

  name                 = "complete-ccn"
  qos                  = "AU"
  charge_type          = "POSTPAID"
  bandwidth_limit_type = "INTER_REGION_LIMIT"
  route_ecmp_flag      = true

  attachments = {
    vpc = {
      instance_id     = var.vpc_id
      instance_type   = "VPC"
      instance_region = var.region
      description     = "Attach primary VPC"
    }
  }

  project     = "examples"
  environment = "complete"
}
''',
            "outputs.tf": '''
output "ccn_id" { value = module.ccn.ccn_id }
output "attachment_ids" { value = module.ccn.attachment_ids }
''',
            "README.md": "# CCN Complete Example\n",
        },
    )


def dc() -> None:
    scaffold_module(
        "dc",
        """# Direct Connect Gateway Module

Direct Connect Gateway (专线网关). Physical dedicated lines (海外/境内专线电路) are typically ordered in the console; this module manages the **DC Gateway** attached to VPC or CCN.
""",
        '''
variable "name" {
  type        = string
  description = "DC Gateway name"
}

variable "network_type" {
  type        = string
  description = "VPC or CCN"
  default     = "VPC"

  validation {
    condition     = contains(["VPC", "CCN"], var.network_type)
    error_message = "network_type must be VPC or CCN."
  }
}

variable "network_instance_id" {
  type        = string
  description = "VPC ID or CCN ID depending on network_type"
}

variable "gateway_type" {
  type        = string
  description = "NORMAL or NAT (CCN only supports NORMAL)"
  default     = "NORMAL"
}

variable "cnn_route_type" {
  type        = string
  description = "BGP or STATIC (CCN DCG)"
  default     = null
}
''',
        '''
resource "tencentcloud_dc_gateway" "this" {
  name                = var.name
  network_type        = var.network_type
  network_instance_id = var.network_instance_id
  gateway_type        = var.gateway_type
  cnn_route_type      = var.cnn_route_type
  tags                = local.default_tags
}
''',
        '''
output "dc_gateway_id" {
  description = "Direct Connect Gateway ID"
  value       = tencentcloud_dc_gateway.this.id
}
''',
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "vpc_id" { type = string }
''',
            "main.tf": '''
module "dc" {
  source = "../.."

  name                = "basic-dcg"
  network_type        = "VPC"
  network_instance_id = var.vpc_id
  project             = "examples"
  environment         = "basic"
}
''',
            "outputs.tf": "output \"dc_gateway_id\" { value = module.dc.dc_gateway_id }\n",
            "README.md": "# DC Basic Example\n",
        },
        {
            "versions.tf": ex_versions(),
            "variables.tf": ex_region() + '''
variable "ccn_id" { type = string }
''',
            "main.tf": '''
module "dc" {
  source = "../.."

  name                = "complete-dcg-ccn"
  network_type        = "CCN"
  network_instance_id = var.ccn_id
  gateway_type        = "NORMAL"
  project             = "examples"
  environment         = "complete"
}
''',
            "outputs.tf": "output \"dc_gateway_id\" { value = module.dc.dc_gateway_id }\n",
            "README.md": "# DC Complete Example (CCN)\n",
        },
    )


if __name__ == "__main__":
    lighthouse()
    bastion()
    ccn()
    dc()
    print("phase4a done")
