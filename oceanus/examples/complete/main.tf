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


variable "work_space_id" {
  type = string
}

variable "cluster_id" {
  type = string
}

variable "cos_bucket" {
  type = string
}

module "oceanus" {
  source = "../.."

  work_space_id = var.work_space_id
  folders = {
    prod = {
      folder_name = "prod-jobs"
    }
  }
  jobs = {
    orders = {
      name          = "prod-orders-sql"
      job_type      = 1
      cluster_type  = 2
      cluster_id    = var.cluster_id
      cu_mem        = 8
      folder_key    = "prod"
      flink_version = "Flink-1.16"
      remark        = "Orders stream"
    }
  }
  resources = {
    udf = {
      name       = "prod-udf"
      bucket     = var.cos_bucket
      path       = "OceanusResource/udf.jar"
      region     = var.region
      folder_key = "prod"
    }
  }
  project     = "examples"
  environment = "complete"
}

output "job_ids" {
  value = module.oceanus.job_ids
}

output "resource_ids" {
  value = module.oceanus.resource_ids
}
