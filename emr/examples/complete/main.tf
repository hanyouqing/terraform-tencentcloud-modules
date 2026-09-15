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

variable "security_group_id" {
  type = string
}

variable "password" {
  type      = string
  sensitive = true
}

variable "node_spec_family" {
  type    = string
  default = "S5"
}

module "emr" {
  source = "../.."

  instance_name     = "prod-emr"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_group_id = var.security_group_id
  password          = var.password
  softwares = [
    "zookeeper-3.6.1",
    "hadoop-3.2.2",
    "spark-3.2.2",
  ]
  support_ha   = 0
  master_count = 1
  core_count   = 3
  node_spec = {
    mem_size  = 16384
    cpu       = 8
    disk_size = 200
    disk_type = "CLOUD_SSD"
    spec      = "CVM.${var.node_spec_family}"
  }
  project     = "examples"
  environment = "complete"
}

output "cluster_id" {
  value = module.emr.cluster_id
}
