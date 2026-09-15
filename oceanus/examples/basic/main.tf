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

module "oceanus" {
  source = "../.."

  work_space_id = var.work_space_id
  folders = {
    app = {
      folder_name = "basic-app"
    }
  }
  jobs = {
    demo = {
      name         = "basic-sql-job"
      job_type     = 1
      cluster_type = 1
      folder_key   = "app"
    }
  }
  project     = "examples"
  environment = "basic"
}

output "job_ids" {
  value = module.oceanus.job_ids
}
