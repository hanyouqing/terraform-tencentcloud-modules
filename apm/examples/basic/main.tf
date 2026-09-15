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

  name        = "basic-apm"
  description = "Basic APM"
  project     = "examples"
  environment = "basic"
}

output "instance_id" {
  value = module.apm.instance_id
}
