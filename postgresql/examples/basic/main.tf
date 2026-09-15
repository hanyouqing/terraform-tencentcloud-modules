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

variable "root_password" {
  type      = string
  sensitive = true
}

module "postgresql" {
  source = "../.."

  name              = "basic-pg"
  availability_zone = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  root_password     = var.root_password
  cpu               = 1
  memory            = 2
  storage           = 50
  project           = "examples"
  environment       = "basic"
}

output "instance_id" {
  value = module.postgresql.instance_id
}
