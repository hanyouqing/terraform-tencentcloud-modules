include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}//vpc"
}

inputs = {
  vpc_name   = "basic-vpc"
  cidr_block = "10.40.0.0/16"

  public_subnets = {
    public-a = {
      name              = "basic-public-a"
      cidr_block        = "10.40.0.0/24"
      availability_zone = "ap-guangzhou-3"
    }
  }

  private_subnets = {
    private-a = {
      name              = "basic-private-a"
      cidr_block        = "10.40.10.0/24"
      availability_zone = "ap-guangzhou-3"
    }
  }

  create_nat_gateway = false
}
