module "cvm" {
  source = "../.."

  instance_name      = "complete-cvm"
  instance_count     = 2
  availability_zone  = var.availability_zone
  instance_type      = "S5.LARGE8"
  vpc_id             = var.vpc_id
  subnet_id          = var.subnet_id
  security_group_ids = var.security_group_ids
  key_ids            = var.key_ids
  system_disk_type   = "CLOUD_SSD"
  system_disk_size   = 100
  data_disks = [
    {
      data_disk_type = "CLOUD_SSD"
      data_disk_size = 200
      encrypt        = true
    }
  ]
  user_data_raw = <<-EOT
    #!/bin/bash
    apt-get update -y
  EOT
  project       = "examples"
  environment   = "complete"
}
