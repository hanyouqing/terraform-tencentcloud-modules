module "ccn" {
  source = "../.."

  name                 = "complete-ccn"
  qos                  = "AU"
  charge_type          = "POSTPAID"
  bandwidth_limit_type = "INTER_REGION_LIMIT"
  route_ecmp_flag      = true

  attachments = {
    vpc = {
      instance_id     = var.vpc_id
      instance_type   = "VPC"
      instance_region = var.region
      description     = "Attach primary VPC"
    }
  }

  project     = "examples"
  environment = "complete"
}
