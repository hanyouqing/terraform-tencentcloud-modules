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

variable "availability_zone" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "password" {
  type      = string
  sensitive = true
}

variable "acl_white_list" {
  type    = list(string)
  default = ["10.0.0.0/8"]
}

module "elasticsearch" {
  source = "../.."

  instance_name       = "prod-es"
  availability_zone   = var.availability_zone
  vpc_id              = var.vpc_id
  subnet_id           = var.subnet_id
  password            = var.password
  license_type        = "basic"
  basic_security_type = 2
  acl_white_list      = var.acl_white_list
  web_node = {
    node_num  = 1
    node_type = "ES.S1.MEDIUM4"
  }
  node_info_list = [
    {
      node_num  = 3
      node_type = "ES.S1.LARGE16"
      type      = "hotData"
      disk_size = 200
      disk_type = "CLOUD_SSD"
      encrypt   = true
    }
  ]
  cos_backup = {
    is_auto_backup = true
    backup_time    = "02:00"
  }
  project     = "examples"
  environment = "complete"
}

output "instance_id" {
  value = module.elasticsearch.instance_id
}

output "kibana_url" {
  value = module.elasticsearch.kibana_url
}
