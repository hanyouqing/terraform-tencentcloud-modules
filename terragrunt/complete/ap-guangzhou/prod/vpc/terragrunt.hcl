include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}//vpc"
}

inputs = {
  vpc_name   = "prod-vpc"
  cidr_block = "10.50.0.0/16"

  public_subnets = {
    public-a = {
      name              = "prod-public-a"
      cidr_block        = "10.50.0.0/24"
      availability_zone = "ap-guangzhou-3"
    }
    public-b = {
      name              = "prod-public-b"
      cidr_block        = "10.50.1.0/24"
      availability_zone = "ap-guangzhou-4"
    }
  }

  private_subnets = {
    private-a = {
      name              = "prod-private-a"
      cidr_block        = "10.50.10.0/24"
      availability_zone = "ap-guangzhou-3"
    }
    private-b = {
      name              = "prod-private-b"
      cidr_block        = "10.50.11.0/24"
      availability_zone = "ap-guangzhou-4"
    }
  }

  create_nat_gateway  = true
  nat_product_version = 2
  nat_eip_count       = 1
  nat_subnet_key      = "private-a"
}
