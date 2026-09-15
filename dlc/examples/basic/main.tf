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


module "dlc" {
  source = "../.."

  data_engine_name = "basic-dlc"
  size             = 16
  project          = "examples"
  environment      = "basic"
}

output "data_engine_id" {
  value = module.dlc.data_engine_id
}
