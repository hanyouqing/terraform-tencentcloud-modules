module "tke" {
  source = "../.."

  cluster_name        = "basic-tke"
  vpc_id              = var.vpc_id
  subnet_ids          = var.subnet_ids
  deletion_protection = false
  create_node_pool    = true
  worker_instances = [
    {
      instance_type     = "S5.MEDIUM4"
      availability_zone = var.availability_zone
      subnet_id         = var.subnet_ids[0]
      desired_count     = 1
    }
  ]
  project     = "examples"
  environment = "basic"
}
