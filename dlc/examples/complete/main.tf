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


module "dlc" {
  source = "../.."

  data_engine_name   = "prod-dlc"
  engine_type        = "spark"
  cluster_type       = "spark_cu"
  size               = 64
  min_clusters       = 1
  max_clusters       = 3
  auto_resume        = true
  image_version_name = "Standard-S 1.1"
  engine_exec_type   = "BATCH"
  session_resource_template = {
    driver_size          = "large"
    executor_size        = "large"
    executor_nums        = 2
    executor_max_numbers = 16
  }
  project     = "examples"
  environment = "complete"
}

output "data_engine_id" {
  value = module.dlc.data_engine_id
}
