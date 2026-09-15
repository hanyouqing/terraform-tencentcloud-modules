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

module "apm" {
  source = "../.."

  name                = "prod-apm"
  description         = "Production APM business system"
  trace_duration      = 30
  span_daily_counters = 0
  project             = "examples"
  environment         = "complete"
}

output "instance_id" {
  value = module.apm.instance_id
}
