# Landing Zone Example
#
# Two layers in one root for demo purposes:
# 1) Management: organization OUs / optional members / SCP
# 2) Account baseline: VPC + SG + CVM + COS (run in a workload account)
#
# In production, split these into separate Terraform/Terragrunt roots
# with different credentials (management vs member).

terraform {
  required_version = ">= 1.14.2"

  required_providers {
    tencentcloud = {
      source  = "tencentcloudstack/tencentcloud"
      version = "~> 1.83"
    }
  }
}

provider "tencentcloud" {
  region = var.region
}

variable "region" {
  type    = string
  default = "ap-guangzhou"
}

variable "availability_zones" {
  type    = list(string)
  default = ["ap-guangzhou-3", "ap-guangzhou-4"]
}

variable "app_id" {
  type        = string
  description = "Tencent Cloud APPID for COS bucket naming"
}

variable "admin_cidr" {
  type        = string
  description = "CIDR allowed for SSH"
}

variable "key_ids" {
  type        = list(string)
  description = "SSH key pair IDs"
  default     = []
}

variable "root_node_id" {
  type        = number
  description = "Organization root node ID. Set null to skip organization layer."
  default     = null
}

variable "enable_organization" {
  type        = bool
  description = "Create organization OUs / baseline SCP in the management account"
  default     = false
}

variable "enable_account_baseline" {
  type        = bool
  description = "Create VPC / SG / CVM / COS baseline (workload account)"
  default     = true
}

variable "management_uin" {
  type        = string
  description = "Management account UIN trusted by the baseline ops role (CAM principal)"
  default     = null
}

# ---------------------------------------------------------------------------
# Layer 1 — Management account: multi-account organization
# ---------------------------------------------------------------------------

module "landing_zone_org" {
  source = "../../landing-zone"
  count  = var.enable_organization && var.root_node_id != null ? 1 : 0

  root_node_id        = var.root_node_id
  enable_baseline_scp = true
  create_members      = {}
  project             = "landing-zone"
  environment         = "management"
}

# ---------------------------------------------------------------------------
# Layer 2 — Workload account baseline
# ---------------------------------------------------------------------------

module "vpc" {
  source = "../../vpc"
  count  = var.enable_account_baseline ? 1 : 0

  vpc_name   = "lz-vpc"
  cidr_block = "10.30.0.0/16"

  public_subnets = {
    public-a = {
      name              = "lz-public-a"
      cidr_block        = "10.30.0.0/24"
      availability_zone = var.availability_zones[0]
    }
    public-b = {
      name              = "lz-public-b"
      cidr_block        = "10.30.1.0/24"
      availability_zone = var.availability_zones[1]
    }
  }

  private_subnets = {
    private-a = {
      name              = "lz-private-a"
      cidr_block        = "10.30.10.0/24"
      availability_zone = var.availability_zones[0]
    }
    private-b = {
      name              = "lz-private-b"
      cidr_block        = "10.30.11.0/24"
      availability_zone = var.availability_zones[1]
    }
  }

  create_nat_gateway  = true
  nat_product_version = 2
  nat_eip_count       = 1
  nat_subnet_key      = "private-a"
  project             = "landing-zone"
  environment         = "demo"
}

module "bastion_sg" {
  source = "../../security-group"
  count  = var.enable_account_baseline ? 1 : 0

  name        = "lz-bastion-sg"
  description = "Bastion security group"
  project     = "landing-zone"
  environment = "demo"

  ingress_rules = [
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "22"
      cidr_block  = var.admin_cidr
      description = "SSH from admin"
    }
  ]
}

module "app_sg" {
  source = "../../security-group"
  count  = var.enable_account_baseline ? 1 : 0

  name        = "lz-app-sg"
  description = "App security group"
  project     = "landing-zone"
  environment = "demo"

  ingress_rules = [
    {
      action             = "ACCEPT"
      protocol           = "TCP"
      port               = "22"
      source_security_id = module.bastion_sg[0].security_group_id
      description        = "SSH from bastion"
    },
    {
      action      = "ACCEPT"
      protocol    = "TCP"
      port        = "80"
      cidr_block  = "10.30.0.0/16"
      description = "HTTP from VPC"
    }
  ]
}

module "bastion" {
  source = "../../cvm"
  count  = var.enable_account_baseline ? 1 : 0

  instance_name      = "lz-bastion"
  availability_zone  = var.availability_zones[0]
  vpc_id             = module.vpc[0].vpc_id
  subnet_id          = module.vpc[0].public_subnet_ids["public-a"]
  security_group_ids = [module.bastion_sg[0].security_group_id]
  key_ids            = var.key_ids
  allocate_public_ip = true
  instance_type      = "S5.SMALL2"
  project            = "landing-zone"
  environment        = "demo"
}

module "app" {
  source = "../../cvm"
  count  = var.enable_account_baseline ? 1 : 0

  instance_name      = "lz-app"
  instance_count     = 2
  availability_zone  = var.availability_zones[0]
  vpc_id             = module.vpc[0].vpc_id
  subnet_id          = module.vpc[0].private_subnet_ids["private-a"]
  security_group_ids = [module.app_sg[0].security_group_id]
  key_ids            = var.key_ids
  allocate_public_ip = false
  instance_type      = "S5.MEDIUM4"
  project            = "landing-zone"
  environment        = "demo"
}

module "logs" {
  source = "../../cos"
  count  = var.enable_account_baseline ? 1 : 0

  buckets = {
    logs = {
      bucket            = "lz-logs-${var.app_id}"
      acl               = "private"
      versioning_enable = true
    }
  }

  project     = "landing-zone"
  environment = "demo"
}

module "cam_baseline" {
  source = "../../cam"
  count  = var.enable_account_baseline && var.management_uin != null ? 1 : 0

  roles = {
    lz-ops-readonly = {
      description = "Ops read-only assume role for management account"
      document = jsonencode({
        version = "2.0"
        statement = [{
          effect    = "allow"
          principal = { qcs = ["qcs::cam::uin/${var.management_uin}:root"] }
          action    = ["name/sts:AssumeRole"]
        }]
      })
      policy_names = ["QcloudReadOnlyAccess"]
    }
  }

  project     = "landing-zone"
  environment = "demo"
}

output "organization_node_ids" {
  value = try(module.landing_zone_org[0].node_ids, null)
}

output "vpc_id" {
  value = try(module.vpc[0].vpc_id, null)
}

output "bastion_public_ip" {
  value = try(module.bastion[0].instance_public_ips, null)
}

output "app_private_ips" {
  value = try(module.app[0].instance_private_ips, null)
}

output "logs_bucket_ids" {
  value = try(module.logs[0].bucket_ids, null)
}
