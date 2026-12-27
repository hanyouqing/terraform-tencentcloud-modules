variable "region" {
  type    = string
  default = "ap-guangzhou"
}


module "dlc" {
  source = "../.."

  data_engine_name = "basic-dlc"
  size             = 16
  project          = "examples"
  environment      = "basic"
}

output "data_engine_id" {
  value = module.dlc.data_engine_id
}
