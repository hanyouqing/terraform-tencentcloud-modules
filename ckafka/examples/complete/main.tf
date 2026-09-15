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

variable "zone_ids" {
  type = list(number)
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

module "ckafka" {
  source = "../.."

  instance_name      = "prod-ckafka"
  zone_id            = var.zone_id
  zone_ids           = var.zone_ids
  multi_zone_flag    = true
  vpc_id             = var.vpc_id
  subnet_id          = var.subnet_id
  band_width         = 100
  disk_size          = 500
  disk_type          = "CLOUD_SSD"
  msg_retention_time = 4320
  topics = {
    orders = {
      partition_num = 12
      replica_num   = 3
      retention     = 10080
    }
    audit = {
      partition_num = 6
      replica_num   = 3
      retention     = 20160
    }
  }
  project     = "examples"
  environment = "complete"
}

output "instance_id" {
  value = module.ckafka.instance_id
}

output "topic_ids" {
  value = module.ckafka.topic_ids
}
