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


variable "zip_file" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

module "scf" {
  source = "../.."

  functions = {
    api = {
      name              = "prod-api"
      handler           = "index.main_handler"
      runtime           = "Python3.9"
      zip_file          = var.zip_file
      mem_size          = 512
      timeout           = 30
      vpc_id            = var.vpc_id
      subnet_id         = var.subnet_id
      enable_public_net = false
      environment = {
        ENV = "production"
      }
    }
  }
  project     = "examples"
  environment = "complete"
}

output "function_ids" {
  value = module.scf.function_ids
}
