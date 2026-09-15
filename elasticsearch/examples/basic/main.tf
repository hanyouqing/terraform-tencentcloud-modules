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

module "elasticsearch" {
  source = "../.."

  instance_name     = "basic-es"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  password          = var.password
  project           = "examples"
  environment       = "basic"
}

output "instance_id" {
  value = module.elasticsearch.instance_id
}
