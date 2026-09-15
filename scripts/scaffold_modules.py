#!/usr/bin/env python3
"""Generate enterprise Tencent Cloud Terraform modules (run once from repo root)."""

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

COMMON_TAGS_VARS = '''
variable "project" {
  type        = string
  description = "Project name for tagging"
  default     = "tencentcloud-modules"
}

variable "environment" {
  type        = string
  description = "Environment name for tagging (e.g. development, staging, production)"
  default     = "development"
}

variable "tags" {
  type        = map(string)
  description = "Additional tags applied to all resources"
  default     = {}
}
'''


def write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content.lstrip("\n") if content.startswith("\n") else content)
    print(f"wrote {path.relative_to(ROOT)}")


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


def example_versions() -> str:
    return PROVIDER + '''
provider "tencentcloud" {
  region = var.region
}
'''


def example_region_var() -> str:
    return '''
variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}
'''


# ── VPC ──────────────────────────────────────────────────────────────────────

def vpc_module() -> None:
    m = ROOT / "vpc"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "vpc_name" {
  type        = string
  description = "Name of the VPC"
  default     = "vpc"

  validation {
    condition     = length(var.vpc_name) >= 1 && length(var.vpc_name) <= 60
    error_message = "vpc_name must be 1-60 characters."
  }
}

variable "cidr_block" {
  type        = string
  description = "Primary CIDR block for the VPC"
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.cidr_block))
    error_message = "cidr_block must be a valid IPv4 CIDR."
  }
}

variable "dns_servers" {
  type        = list(string)
  description = "DNS servers for the VPC (0-5 entries)"
  default     = ["183.60.83.19", "183.60.82.98"]
}

variable "is_multicast" {
  type        = bool
  description = "Enable VPC multicast (whitelist restricted; keep false unless required)"
  default     = false
}

variable "assistant_cidrs" {
  type        = set(string)
  description = "Assistant CIDR blocks for the VPC"
  default     = []
}

variable "public_subnets" {
  type = map(object({
    name              = string
    cidr_block        = string
    availability_zone = string
    is_multicast      = optional(bool, false)
  }))
  description = "Map of public subnets (route to EIP / Internet via default route)"
  default     = {}

  validation {
    condition = alltrue([
      for s in values(var.public_subnets) : can(cidrnetmask(s.cidr_block))
    ])
    error_message = "All public_subnets cidr_block values must be valid IPv4 CIDRs."
  }
}

variable "private_subnets" {
  type = map(object({
    name              = string
    cidr_block        = string
    availability_zone = string
    is_multicast      = optional(bool, false)
  }))
  description = "Map of private subnets (optionally route via NAT gateway)"
  default     = {}

  validation {
    condition = alltrue([
      for s in values(var.private_subnets) : can(cidrnetmask(s.cidr_block))
    ])
    error_message = "All private_subnets cidr_block values must be valid IPv4 CIDRs."
  }
}

variable "create_nat_gateway" {
  type        = bool
  description = "Create a NAT gateway and EIPs for private subnet egress"
  default     = false
}

variable "nat_gateway_name" {
  type        = string
  description = "Name of the NAT gateway"
  default     = "nat-gateway"
}

variable "nat_product_version" {
  type        = number
  description = "NAT product version: 1 = traditional, 2 = standard"
  default     = 2

  validation {
    condition     = contains([1, 2], var.nat_product_version)
    error_message = "nat_product_version must be 1 or 2."
  }
}

variable "nat_bandwidth" {
  type        = number
  description = "Traditional NAT max public bandwidth (Mbps). Ignored for standard NAT."
  default     = 100
}

variable "nat_max_concurrent" {
  type        = number
  description = "Traditional NAT max concurrent connections. Ignored for standard NAT."
  default     = 1000000
}

variable "nat_eip_count" {
  type        = number
  description = "Number of EIPs to allocate and bind to the NAT gateway"
  default     = 1

  validation {
    condition     = var.nat_eip_count >= 1 && var.nat_eip_count <= 10
    error_message = "nat_eip_count must be between 1 and 10."
  }
}

variable "nat_subnet_key" {
  type        = string
  description = "Optional private subnet key used as NAT subnet_id. Empty skips subnet binding."
  default     = ""
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("vpc") + '''
resource "tencentcloud_vpc" "this" {
  name           = var.vpc_name
  cidr_block     = var.cidr_block
  dns_servers    = var.dns_servers
  is_multicast   = var.is_multicast
  assistant_cidrs = var.assistant_cidrs

  tags = local.default_tags
}

resource "tencentcloud_route_table" "public" {
  for_each = var.public_subnets

  vpc_id = tencentcloud_vpc.this.id
  name   = "${each.value.name}-rt"

  tags = merge(local.default_tags, { Tier = "public" })
}

resource "tencentcloud_route_table" "private" {
  for_each = var.private_subnets

  vpc_id = tencentcloud_vpc.this.id
  name   = "${each.value.name}-rt"

  tags = merge(local.default_tags, { Tier = "private" })
}

resource "tencentcloud_subnet" "public" {
  for_each = var.public_subnets

  vpc_id            = tencentcloud_vpc.this.id
  name              = each.value.name
  cidr_block        = each.value.cidr_block
  availability_zone = each.value.availability_zone
  is_multicast      = each.value.is_multicast
  route_table_id    = tencentcloud_route_table.public[each.key].id

  tags = merge(local.default_tags, { Tier = "public" })
}

resource "tencentcloud_subnet" "private" {
  for_each = var.private_subnets

  vpc_id            = tencentcloud_vpc.this.id
  name              = each.value.name
  cidr_block        = each.value.cidr_block
  availability_zone = each.value.availability_zone
  is_multicast      = each.value.is_multicast
  route_table_id    = tencentcloud_route_table.private[each.key].id

  tags = merge(local.default_tags, { Tier = "private" })
}

resource "tencentcloud_eip" "nat" {
  count = var.create_nat_gateway ? var.nat_eip_count : 0

  name = "${var.nat_gateway_name}-eip-${count.index + 1}"
  type = "EIP"

  tags = local.default_tags
}

resource "tencentcloud_nat_gateway" "this" {
  count = var.create_nat_gateway ? 1 : 0

  name                = var.nat_gateway_name
  vpc_id              = tencentcloud_vpc.this.id
  nat_product_version = var.nat_product_version
  bandwidth           = var.nat_product_version == 1 ? var.nat_bandwidth : null
  max_concurrent      = var.nat_product_version == 1 ? var.nat_max_concurrent : null
  assigned_eip_set    = [for e in tencentcloud_eip.nat : e.public_ip]
  subnet_id           = var.nat_subnet_key != "" ? tencentcloud_subnet.private[var.nat_subnet_key].id : null

  tags = local.default_tags
}

resource "tencentcloud_route_table_entry" "private_default_nat" {
  for_each = var.create_nat_gateway ? var.private_subnets : {}

  route_table_id         = tencentcloud_route_table.private[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  next_type              = "NAT"
  next_hub               = tencentcloud_nat_gateway.this[0].id
  description            = "Default route via NAT gateway"
}
''')

    write(m / "outputs.tf", '''
output "vpc_id" {
  description = "ID of the VPC"
  value       = tencentcloud_vpc.this.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = tencentcloud_vpc.this.cidr_block
}

output "vpc_name" {
  description = "Name of the VPC"
  value       = tencentcloud_vpc.this.name
}

output "default_route_table_id" {
  description = "Default route table ID created with the VPC"
  value       = tencentcloud_vpc.this.default_route_table_id
}

output "public_subnet_ids" {
  description = "Map of public subnet IDs"
  value       = { for k, v in tencentcloud_subnet.public : k => v.id }
}

output "private_subnet_ids" {
  description = "Map of private subnet IDs"
  value       = { for k, v in tencentcloud_subnet.private : k => v.id }
}

output "public_subnet_cidrs" {
  description = "Map of public subnet CIDR blocks"
  value       = { for k, v in tencentcloud_subnet.public : k => v.cidr_block }
}

output "private_subnet_cidrs" {
  description = "Map of private subnet CIDR blocks"
  value       = { for k, v in tencentcloud_subnet.private : k => v.cidr_block }
}

output "public_route_table_ids" {
  description = "Map of public route table IDs"
  value       = { for k, v in tencentcloud_route_table.public : k => v.id }
}

output "private_route_table_ids" {
  description = "Map of private route table IDs"
  value       = { for k, v in tencentcloud_route_table.private : k => v.id }
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway"
  value       = var.create_nat_gateway ? tencentcloud_nat_gateway.this[0].id : null
}

output "nat_eip_public_ips" {
  description = "Public IPs bound to the NAT gateway"
  value       = [for e in tencentcloud_eip.nat : e.public_ip]
}
''')

    write(m / "README.md", '''# VPC Module

Enterprise VPC for Tencent Cloud with public/private subnets, custom route tables, and optional NAT gateway.

## Features

- VPC with DNS servers and optional assistant CIDRs
- Public and private subnet maps with dedicated route tables
- Optional NAT gateway (standard/traditional) with EIP allocation
- Default private-subnet route `0.0.0.0/0 → NAT` when NAT is enabled
- Consistent tagging (`ManagedBy`, `Module`, `Project`, `Environment`)

## Usage

```hcl
module "vpc" {
  source = "git::https://github.com/hanyouqing/terraform-tencentcloud-modules.git//vpc?ref=v1.0.0"

  vpc_name   = "prod-vpc"
  cidr_block = "10.0.0.0/16"

  public_subnets = {
    public-a = {
      name              = "public-a"
      cidr_block        = "10.0.0.0/24"
      availability_zone = "ap-guangzhou-3"
    }
  }

  private_subnets = {
    private-a = {
      name              = "private-a"
      cidr_block        = "10.0.10.0/24"
      availability_zone = "ap-guangzhou-3"
    }
  }

  create_nat_gateway = true
  project            = "demo"
  environment        = "production"
}
```

<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
''')

    # examples
    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var() + '''
variable "availability_zone" {
  type        = string
  description = "Availability zone for subnets"
  default     = "ap-guangzhou-3"
}
''')
    write(m / "examples/basic/main.tf", '''
module "vpc" {
  source = "../.."

  vpc_name   = "basic-vpc"
  cidr_block = "10.10.0.0/16"

  public_subnets = {
    public-a = {
      name              = "basic-public-a"
      cidr_block        = "10.10.0.0/24"
      availability_zone = var.availability_zone
    }
  }

  private_subnets = {
    private-a = {
      name              = "basic-private-a"
      cidr_block        = "10.10.10.0/24"
      availability_zone = var.availability_zone
    }
  }

  create_nat_gateway = false
  project            = "examples"
  environment        = "basic"
}
''')
    write(m / "examples/basic/outputs.tf", '''
output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}
''')
    write(m / "examples/basic/README.md", "# VPC Basic Example\n\nMinimal VPC with one public and one private subnet (no NAT).\n")

    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var() + '''
variable "availability_zones" {
  type        = list(string)
  description = "Two AZs for multi-AZ subnets"
  default     = ["ap-guangzhou-3", "ap-guangzhou-4"]
}
''')
    write(m / "examples/complete/main.tf", '''
module "vpc" {
  source = "../.."

  vpc_name   = "complete-vpc"
  cidr_block = "10.20.0.0/16"

  public_subnets = {
    public-a = {
      name              = "complete-public-a"
      cidr_block        = "10.20.0.0/24"
      availability_zone = var.availability_zones[0]
    }
    public-b = {
      name              = "complete-public-b"
      cidr_block        = "10.20.1.0/24"
      availability_zone = var.availability_zones[1]
    }
  }

  private_subnets = {
    private-a = {
      name              = "complete-private-a"
      cidr_block        = "10.20.10.0/24"
      availability_zone = var.availability_zones[0]
    }
    private-b = {
      name              = "complete-private-b"
      cidr_block        = "10.20.11.0/24"
      availability_zone = var.availability_zones[1]
    }
  }

  create_nat_gateway  = true
  nat_product_version = 2
  nat_eip_count       = 2
  nat_subnet_key      = "private-a"
  project             = "examples"
  environment         = "complete"
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "vpc_id" {
  value = module.vpc.vpc_id
}

output "nat_gateway_id" {
  value = module.vpc.nat_gateway_id
}

output "nat_eip_public_ips" {
  value = module.vpc.nat_eip_public_ips
}
''')
    write(m / "examples/complete/README.md", "# VPC Complete Example\n\nMulti-AZ VPC with standard NAT gateway and dual EIPs.\n")


# ── Security Group ────────────────────────────────────────────────────────────

def security_group_module() -> None:
    m = ROOT / "security-group"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "name" {
  type        = string
  description = "Name of the security group"
}

variable "description" {
  type        = string
  description = "Description of the security group"
  default     = "Managed by Terraform"
}

variable "project_id" {
  type        = number
  description = "Project ID"
  default     = 0
}

variable "ingress_rules" {
  type = list(object({
    action             = string
    protocol           = optional(string, "TCP")
    port               = optional(string, "ALL")
    cidr_block         = optional(string, null)
    ipv6_cidr_block    = optional(string, null)
    source_security_id = optional(string, null)
    description        = optional(string, "")
  }))
  description = "Ordered ingress rules. Default empty (locked down)."
  default     = []

  validation {
    condition = alltrue([
      for r in var.ingress_rules : contains(["ACCEPT", "DROP"], r.action)
    ])
    error_message = "ingress_rules.action must be ACCEPT or DROP."
  }
}

variable "egress_rules" {
  type = list(object({
    action             = string
    protocol           = optional(string, "ALL")
    port               = optional(string, "ALL")
    cidr_block         = optional(string, null)
    ipv6_cidr_block    = optional(string, null)
    source_security_id = optional(string, null)
    description        = optional(string, "")
  }))
  description = "Ordered egress rules. Default allows all outbound."
  default = [
    {
      action      = "ACCEPT"
      protocol    = "ALL"
      port        = "ALL"
      cidr_block  = "0.0.0.0/0"
      description = "Allow all outbound"
    }
  ]
}

variable "manage_rules" {
  type        = bool
  description = "Whether to manage rules via tencentcloud_security_group_rule_set"
  default     = true
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("security-group") + '''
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
''')

    write(m / "outputs.tf", '''
output "security_group_id" {
  description = "ID of the security group"
  value       = tencentcloud_security_group.this.id
}

output "security_group_name" {
  description = "Name of the security group"
  value       = tencentcloud_security_group.this.name
}
''')

    write(m / "README.md", '''# Security Group Module

Production security group with ordered rule sets. Ingress defaults to locked-down (empty).

<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
''')

    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var() + '''
variable "allowed_ssh_cidr" {
  type        = string
  description = "CIDR allowed for SSH (do not use 0.0.0.0/0 in production)"
}
''')
    write(m / "examples/basic/main.tf", '''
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
''')
    write(m / "examples/basic/outputs.tf", '''
output "security_group_id" {
  value = module.web_sg.security_group_id
}
''')
    write(m / "examples/basic/README.md", "# Security Group Basic Example\n")

    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var())
    write(m / "examples/complete/main.tf", '''
module "app_sg" {
  source = "../.."

  name        = "complete-app-sg"
  description = "App tier SG"
  project     = "examples"
  environment = "complete"

  ingress_rules = [
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "8080"
      cidr_block  = "10.0.0.0/8"
      description = "App from private networks"
    }
  ]
}

module "db_sg" {
  source = "../.."

  name        = "complete-db-sg"
  description = "DB tier SG"
  project     = "examples"
  environment = "complete"

  ingress_rules = [
    {
      action             = "ACCEPT"
      protocol           = "TCP"
      port               = "3306"
      source_security_id = module.app_sg.security_group_id
      description        = "MySQL from app SG"
    }
  ]
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "app_sg_id" {
  value = module.app_sg.security_group_id
}

output "db_sg_id" {
  value = module.db_sg.security_group_id
}
''')
    write(m / "examples/complete/README.md", "# Security Group Complete Example\n")


# ── CVM ───────────────────────────────────────────────────────────────────────

def cvm_module() -> None:
    m = ROOT / "cvm"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "instance_name" {
  type        = string
  description = "Base name for CVM instances"
}

variable "instance_count" {
  type        = number
  description = "Number of instances to create"
  default     = 1

  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 100
    error_message = "instance_count must be between 1 and 100."
  }
}

variable "availability_zone" {
  type        = string
  description = "Availability zone"
}

variable "image_id" {
  type        = string
  description = "Image ID. If null, resolved from image_os_name filters."
  default     = null
}

variable "image_os_name" {
  type        = string
  description = "OS name filter used when image_id is null"
  default     = "Ubuntu Server 22.04 LTS"
}

variable "instance_type" {
  type        = string
  description = "CVM instance type (e.g. S5.MEDIUM4)"
  default     = "S5.MEDIUM4"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "security_group_ids" {
  type        = list(string)
  description = "Security group IDs"
  default     = []
}

variable "allocate_public_ip" {
  type        = bool
  description = "Allocate public IP (prefer false for private workloads)"
  default     = false
}

variable "internet_max_bandwidth_out" {
  type        = number
  description = "Public outbound bandwidth Mbps when allocate_public_ip is true"
  default     = 10
}

variable "system_disk_type" {
  type        = string
  description = "System disk type"
  default     = "CLOUD_PREMIUM"

  validation {
    condition     = contains(["LOCAL_BASIC", "LOCAL_SSD", "CLOUD_BASIC", "CLOUD_SSD", "CLOUD_PREMIUM", "CLOUD_BSSD", "CLOUD_HSSD", "CLOUD_TSSD"], var.system_disk_type)
    error_message = "Invalid system_disk_type."
  }
}

variable "system_disk_size" {
  type        = number
  description = "System disk size in GB"
  default     = 50
}

variable "data_disks" {
  type = list(object({
    data_disk_type        = string
    data_disk_size        = number
    encrypt               = optional(bool, true)
    delete_with_instance  = optional(bool, true)
    throughput_performance = optional(number, null)
  }))
  description = "Optional data disks"
  default     = []
}

variable "password" {
  type        = string
  description = "Login password (mutually exclusive with key_ids / key_name in practice)"
  default     = null
  sensitive   = true
}

variable "key_ids" {
  type        = list(string)
  description = "SSH key pair IDs"
  default     = []
}

variable "hostname" {
  type        = string
  description = "Hostname prefix"
  default     = null
}

variable "user_data_raw" {
  type        = string
  description = "User data script (plain text; module base64-encodes)"
  default     = null
}

variable "instance_charge_type" {
  type        = string
  description = "POSTPAID_BY_HOUR or PREPAID"
  default     = "POSTPAID_BY_HOUR"
}

variable "disable_security_service" {
  type        = bool
  description = "Disable YunJing security agent"
  default     = false
}

variable "disable_monitor_service" {
  type        = bool
  description = "Disable cloud monitor agent"
  default     = false
}

variable "cam_role_name" {
  type        = string
  description = "CAM role name attached to the instance"
  default     = null
}

variable "placement_group_id" {
  type        = string
  description = "Placement group ID"
  default     = null
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("cvm") + '''
data "tencentcloud_images" "this" {
  count = var.image_id == null ? 1 : 0

  image_type       = ["PUBLIC_IMAGE"]
  os_name          = var.image_os_name
  result_output_file = null
}

locals {
  image_id = var.image_id != null ? var.image_id : try(data.tencentcloud_images.this[0].images[0].image_id, null)
  user_data = var.user_data_raw != null ? base64encode(var.user_data_raw) : null
}

resource "tencentcloud_instance" "this" {
  count = var.instance_count

  instance_name              = var.instance_count > 1 ? "${var.instance_name}-${count.index + 1}" : var.instance_name
  availability_zone          = var.availability_zone
  image_id                   = local.image_id
  instance_type              = var.instance_type
  vpc_id                     = var.vpc_id
  subnet_id                  = var.subnet_id
  security_groups            = length(var.security_group_ids) > 0 ? var.security_group_ids : null
  allocate_public_ip         = var.allocate_public_ip
  internet_max_bandwidth_out = var.allocate_public_ip ? var.internet_max_bandwidth_out : 0
  system_disk_type           = var.system_disk_type
  system_disk_size           = var.system_disk_size
  password                   = var.password
  key_ids                    = length(var.key_ids) > 0 ? var.key_ids : null
  hostname                   = var.hostname != null ? (var.instance_count > 1 ? "${var.hostname}-${count.index + 1}" : var.hostname) : null
  user_data                  = local.user_data
  instance_charge_type       = var.instance_charge_type
  disable_security_service   = var.disable_security_service
  disable_monitor_service    = var.disable_monitor_service
  cam_role_name              = var.cam_role_name
  placement_group_id         = var.placement_group_id

  dynamic "data_disks" {
    for_each = var.data_disks
    content {
      data_disk_type         = data_disks.value.data_disk_type
      data_disk_size         = data_disks.value.data_disk_size
      encrypt                = data_disks.value.encrypt
      delete_with_instance   = data_disks.value.delete_with_instance
      throughput_performance = data_disks.value.throughput_performance
    }
  }

  tags = local.default_tags

  lifecycle {
    precondition {
      condition     = local.image_id != null
      error_message = "No image found. Set image_id or adjust image_os_name."
    }
  }
}
''')

    write(m / "outputs.tf", '''
output "instance_ids" {
  description = "List of CVM instance IDs"
  value       = tencentcloud_instance.this[*].id
}

output "instance_private_ips" {
  description = "Private IPs"
  value       = tencentcloud_instance.this[*].private_ip
}

output "instance_public_ips" {
  description = "Public IPs (empty when allocate_public_ip is false)"
  value       = tencentcloud_instance.this[*].public_ip
}

output "instance_names" {
  description = "Instance names"
  value       = tencentcloud_instance.this[*].instance_name
}
''')

    write(m / "README.md", '''# CVM Module

Cloud Virtual Machine module with image lookup, encrypted data disks, and private-by-default networking.

<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
''')

    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var() + '''
variable "availability_zone" {
  type    = string
  default = "ap-guangzhou-3"
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "security_group_ids" {
  type    = list(string)
  default = []
}

variable "key_ids" {
  type    = list(string)
  default = []
}
''')
    write(m / "examples/basic/main.tf", '''
module "cvm" {
  source = "../.."

  instance_name      = "basic-cvm"
  availability_zone  = var.availability_zone
  vpc_id             = var.vpc_id
  subnet_id          = var.subnet_id
  security_group_ids = var.security_group_ids
  key_ids            = var.key_ids
  allocate_public_ip = false
  project            = "examples"
  environment        = "basic"
}
''')
    write(m / "examples/basic/outputs.tf", '''
output "instance_ids" {
  value = module.cvm.instance_ids
}
''')
    write(m / "examples/basic/README.md", "# CVM Basic Example\n")

    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var() + '''
variable "availability_zone" {
  type    = string
  default = "ap-guangzhou-3"
}

variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "security_group_ids" {
  type    = list(string)
  default = []
}
variable "key_ids" {
  type    = list(string)
  default = []
}
''')
    write(m / "examples/complete/main.tf", '''
module "cvm" {
  source = "../.."

  instance_name     = "complete-cvm"
  instance_count    = 2
  availability_zone = var.availability_zone
  instance_type     = "S5.LARGE8"
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_group_ids = var.security_group_ids
  key_ids           = var.key_ids
  system_disk_type  = "CLOUD_SSD"
  system_disk_size  = 100
  data_disks = [
    {
      data_disk_type = "CLOUD_SSD"
      data_disk_size = 200
      encrypt        = true
    }
  ]
  user_data_raw = <<-EOT
    #!/bin/bash
    apt-get update -y
  EOT
  project     = "examples"
  environment = "complete"
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "instance_ids" {
  value = module.cvm.instance_ids
}

output "private_ips" {
  value = module.cvm.instance_private_ips
}
''')
    write(m / "examples/complete/README.md", "# CVM Complete Example\n")


# ── COS ───────────────────────────────────────────────────────────────────────

def cos_module() -> None:
    m = ROOT / "cos"
    write(m / "versions.tf", PROVIDER)
    write(m / "variables.tf", '''
variable "buckets" {
  type = map(object({
    bucket               = string
    acl                  = optional(string, "private")
    versioning_enable    = optional(bool, true)
    encryption_algorithm = optional(string, "AES256")
    force_clean          = optional(bool, false)
    multi_az             = optional(bool, false)
    enable_intelligent_tiering = optional(bool, false)
    lifecycle_rules = optional(list(object({
      id      = string
      enabled = optional(bool, true)
      filter_prefix = optional(string, "")
      expiration_days = optional(number, null)
      transition = optional(list(object({
        days          = number
        storage_class = string
      })), [])
      noncurrent_version_expiration_days = optional(number, null)
    })), [])
  }))
  description = "Map of COS buckets. bucket format: name-appid"

  validation {
    condition = alltrue([
      for b in values(var.buckets) : contains(["private", "public-read", "public-read-write"], b.acl)
    ])
    error_message = "acl must be private, public-read, or public-read-write."
  }
}
''' + COMMON_TAGS_VARS)

    write(m / "main.tf", default_tags("cos") + '''
resource "tencentcloud_cos_bucket" "this" {
  for_each = var.buckets

  bucket               = each.value.bucket
  acl                  = each.value.acl
  versioning_enable    = each.value.versioning_enable
  force_clean          = each.value.force_clean
  multi_az             = each.value.multi_az
  enable_intelligent_tiering = each.value.enable_intelligent_tiering

  encryption {
    algorithm = each.value.encryption_algorithm
  }

  dynamic "lifecycle_rules" {
    for_each = each.value.lifecycle_rules
    content {
      filter_prefix = lifecycle_rules.value.filter_prefix
      id            = lifecycle_rules.value.id
      status        = lifecycle_rules.value.enabled ? "Enabled" : "Disabled"

      dynamic "expiration" {
        for_each = lifecycle_rules.value.expiration_days != null ? [lifecycle_rules.value.expiration_days] : []
        content {
          days = expiration.value
        }
      }

      dynamic "transition" {
        for_each = lifecycle_rules.value.transition
        content {
          days          = transition.value.days
          storage_class = transition.value.storage_class
        }
      }

      dynamic "noncurrent_version_expiration" {
        for_each = lifecycle_rules.value.noncurrent_version_expiration_days != null ? [lifecycle_rules.value.noncurrent_version_expiration_days] : []
        content {
          days = noncurrent_version_expiration.value
        }
      }
    }
  }

  tags = local.default_tags
}
''')

    write(m / "outputs.tf", '''
output "bucket_ids" {
  description = "Map of COS bucket IDs"
  value       = { for k, v in tencentcloud_cos_bucket.this : k => v.id }
}

output "bucket_urls" {
  description = "Map of COS bucket URLs"
  value       = { for k, v in tencentcloud_cos_bucket.this : k => v.cos_bucket_url }
}
''')

    write(m / "README.md", '''# COS Module

Cloud Object Storage with private ACL, AES256 encryption, and versioning enabled by default.

<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
''')

    write(m / "examples/basic/versions.tf", example_versions())
    write(m / "examples/basic/variables.tf", example_region_var() + '''
variable "app_id" {
  type        = string
  description = "Tencent Cloud APPID used in bucket naming"
}
''')
    write(m / "examples/basic/main.tf", '''
module "cos" {
  source = "../.."

  buckets = {
    logs = {
      bucket            = "tf-basic-logs-${var.app_id}"
      acl               = "private"
      versioning_enable = true
    }
  }

  project     = "examples"
  environment = "basic"
}
''')
    write(m / "examples/basic/outputs.tf", '''
output "bucket_ids" {
  value = module.cos.bucket_ids
}
''')
    write(m / "examples/basic/README.md", "# COS Basic Example\n")

    write(m / "examples/complete/versions.tf", example_versions())
    write(m / "examples/complete/variables.tf", example_region_var() + '''
variable "app_id" {
  type = string
}
''')
    write(m / "examples/complete/main.tf", '''
module "cos" {
  source = "../.."

  buckets = {
    data = {
      bucket            = "tf-complete-data-${var.app_id}"
      acl               = "private"
      versioning_enable = true
      multi_az          = true
      lifecycle_rules = [
        {
          id              = "archive-old"
          enabled         = true
          filter_prefix   = "logs/"
          expiration_days = 365
          transition = [
            {
              days          = 30
              storage_class = "STANDARD_IA"
            }
          ]
          noncurrent_version_expiration_days = 90
        }
      ]
    }
  }

  project     = "examples"
  environment = "complete"
}
''')
    write(m / "examples/complete/outputs.tf", '''
output "bucket_ids" {
  value = module.cos.bucket_ids
}
''')
    write(m / "examples/complete/README.md", "# COS Complete Example\n")


if __name__ == "__main__":
    vpc_module()
    security_group_module()
    cvm_module()
    cos_module()
    print("phase1 done")
