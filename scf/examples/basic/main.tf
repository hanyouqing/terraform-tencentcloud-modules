variable "region" {
  type    = string
  default = "ap-guangzhou"
}


variable "zip_file" {
  type = string
}

module "scf" {
  source = "../.."

  functions = {
    hello = {
      name     = "basic-hello"
      handler  = "index.main_handler"
      runtime  = "Python3.9"
      zip_file = var.zip_file
      mem_size = 128
    }
  }
  project     = "examples"
  environment = "basic"
}

output "function_ids" {
  value = module.scf.function_ids
}
