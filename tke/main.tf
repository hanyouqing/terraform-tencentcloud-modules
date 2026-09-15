locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/tke"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_kubernetes_cluster" "this" {
  cluster_name                 = var.cluster_name
  vpc_id                       = var.vpc_id
  cluster_cidr                 = var.cluster_cidr
  cluster_version              = var.cluster_version
  cluster_os                   = var.cluster_os
  cluster_deploy_type          = var.cluster_deploy_type
  network_type                 = var.network_type
  cluster_max_pod_num          = var.cluster_max_pod_num
  cluster_max_service_num      = var.cluster_max_service_num
  service_cidr                 = var.service_cidr
  deletion_protection          = var.deletion_protection
  cluster_internet             = false
  cluster_intranet             = true
  ignore_cluster_cidr_conflict = false
  tags                         = local.default_tags

  dynamic "worker_config" {
    for_each = length(var.worker_instances) > 0 && !var.create_node_pool ? var.worker_instances : []
    content {
      instance_type        = worker_config.value.instance_type
      availability_zone    = worker_config.value.availability_zone
      subnet_id            = worker_config.value.subnet_id
      instance_charge_type = worker_config.value.instance_charge_type
      system_disk_type     = worker_config.value.system_disk_type
      system_disk_size     = worker_config.value.system_disk_size
      data_disk {
        disk_type = worker_config.value.data_disk_size > 0 ? worker_config.value.data_disk_type : null
        disk_size = worker_config.value.data_disk_size
      }
      count = worker_config.value.desired_count
    }
  }
}

resource "tencentcloud_kubernetes_node_pool" "this" {
  count = var.create_node_pool && length(var.worker_instances) > 0 ? 1 : 0

  name                     = var.node_pool_name
  cluster_id               = tencentcloud_kubernetes_cluster.this.id
  max_size                 = max([for w in var.worker_instances : w.desired_count]...)
  min_size                 = 1
  desired_capacity         = sum([for w in var.worker_instances : w.desired_count])
  vpc_id                   = var.vpc_id
  subnet_ids               = var.subnet_ids
  retry_policy             = "INCREMENTAL_INTERVALS"
  enable_auto_scale        = true
  multi_zone_subnet_policy = "EQUALITY"

  auto_scaling_config {
    instance_type      = var.worker_instances[0].instance_type
    system_disk_type   = var.worker_instances[0].system_disk_type
    system_disk_size   = var.worker_instances[0].system_disk_size
    security_group_ids = []

    data_disk {
      disk_type = var.worker_instances[0].data_disk_type
      disk_size = var.worker_instances[0].data_disk_size
    }
  }

  labels = {
    ManagedBy = "terraform"
  }
}
