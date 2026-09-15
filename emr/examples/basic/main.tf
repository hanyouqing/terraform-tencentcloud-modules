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

  instance_name     = "basic-emr"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_group_id = var.security_group_id
  password          = var.password
  softwares         = ["zookeeper-3.6.1"]
  master_count      = 1
  core_count        = 2
  node_spec = {
    spec = "CVM.${var.node_spec_family}"
  }
  project     = "examples"
  environment = "basic"
}

output "cluster_id" {
  value = module.emr.cluster_id
}
