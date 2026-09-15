terraform {
  source = "${get_repo_root()}//cvm"
}

dependency "vpc" {
  config_path = "../vpc"

  mock_outputs = {
    vpc_id            = "vpc-mock"
    private_subnet_ids = { private-a = "subnet-mock" }
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "sg" {
  config_path = "../security-group"

  mock_outputs = {
    security_group_id = "sg-mock"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  instance_name      = "tg-cvm"
  availability_zone  = "ap-guangzhou-3"
  vpc_id             = dependency.vpc.outputs.vpc_id
  subnet_id          = dependency.vpc.outputs.private_subnet_ids["private-a"]
  security_group_ids = [dependency.sg.outputs.security_group_id]
  allocate_public_ip = false
}
