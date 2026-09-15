module "tke" {
  source = "../.."

  cluster_name        = "complete-tke"
  vpc_id              = var.vpc_id
  subnet_ids          = var.subnet_ids
  cluster_version     = "1.28.3"
  deletion_protection = true
  create_node_pool    = true
  worker_instances = [
    {
      instance_type     = "S5.LARGE8"
      availability_zone = var.availability_zones[0]
      subnet_id         = var.subnet_ids[0]
      desired_count     = 2
      system_disk_type  = "CLOUD_SSD"
      data_disk_size    = 200
    }
  ]
  project     = "examples"
  environment = "complete"
}
