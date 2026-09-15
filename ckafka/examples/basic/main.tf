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

variable "zone_id" {
  type = number
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

module "ckafka" {
  source = "../.."

  instance_name = "basic-ckafka"
  zone_id       = var.zone_id
  vpc_id        = var.vpc_id
  subnet_id     = var.subnet_id
  topics = {
    events = {
      partition_num = 3
      replica_num   = 2
    }
  }
  project     = "examples"
  environment = "basic"
}

output "instance_id" {
  value = module.ckafka.instance_id
}
