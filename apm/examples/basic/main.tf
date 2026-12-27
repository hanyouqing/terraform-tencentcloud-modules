variable "region" {
  type    = string
  default = "ap-guangzhou"
}

module "apm" {
  source = "../.."

  name        = "basic-apm"
  description = "Basic APM"
  project     = "examples"
  environment = "basic"
}

output "instance_id" {
  value = module.apm.instance_id
}
