locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/cvm"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

data "tencentcloud_images" "this" {
  count = var.image_id == null ? 1 : 0

  image_type = ["PUBLIC_IMAGE"]
  os_name    = var.image_os_name
}

locals {
  image_id  = var.image_id != null ? var.image_id : try(data.tencentcloud_images.this[0].images[0].image_id, null)
  user_data = var.user_data_raw != null ? base64encode(var.user_data_raw) : null
}

resource "tencentcloud_instance" "this" {
  count = var.instance_count

  instance_name              = var.instance_count > 1 ? "${var.instance_name}-${count.index + 1}" : var.instance_name
  availability_zone          = var.availability_zone
  image_id                   = local.image_id
  instance_type              = var.instance_type
  vpc_id                     = var.vpc_id
  subnet_id                  = var.subnet_id
  security_groups            = length(var.security_group_ids) > 0 ? var.security_group_ids : null
  allocate_public_ip         = var.allocate_public_ip
  internet_max_bandwidth_out = var.allocate_public_ip ? var.internet_max_bandwidth_out : 0
  system_disk_type           = var.system_disk_type
  system_disk_size           = var.system_disk_size
  password                   = var.password
  key_ids                    = length(var.key_ids) > 0 ? var.key_ids : null
  hostname                   = var.hostname != null ? (var.instance_count > 1 ? "${var.hostname}-${count.index + 1}" : var.hostname) : null
  user_data                  = local.user_data
  instance_charge_type       = var.instance_charge_type
  disable_security_service   = var.disable_security_service
  disable_monitor_service    = var.disable_monitor_service
  cam_role_name              = var.cam_role_name
  placement_group_id         = var.placement_group_id

  dynamic "data_disks" {
    for_each = var.data_disks
    content {
      data_disk_type         = data_disks.value.data_disk_type
      data_disk_size         = data_disks.value.data_disk_size
      encrypt                = data_disks.value.encrypt
      delete_with_instance   = data_disks.value.delete_with_instance
      throughput_performance = data_disks.value.throughput_performance
    }
  }

  tags = local.default_tags

  lifecycle {
    precondition {
      condition     = local.image_id != null
      error_message = "No image found. Set image_id or adjust image_os_name."
    }
  }
}
