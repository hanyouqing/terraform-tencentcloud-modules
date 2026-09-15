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


variable "zone" {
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

module "clickhouse" {
  source = "../.."

  instance_name       = "prod-ch"
  zone                = var.zone
  vpc_id              = var.vpc_id
  subnet_id           = var.subnet_id
  ck_default_user_pwd = var.password
  ha_flag             = true
  product_version     = "21.8.12.29"
  data_spec = {
    spec_name = "SCH6"
    count     = 2
    disk_size = 500
  }
  common_spec = {
    spec_name = "SCH6"
    count     = 3
    disk_size = 300
  }
  project     = "examples"
  environment = "complete"
}

output "instance_id" {
  value = module.clickhouse.instance_id
}
