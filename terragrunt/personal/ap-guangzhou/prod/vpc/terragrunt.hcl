include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "envcommon" {
  path   = "${dirname(find_in_parent_folders("root.hcl"))}/_envcommon/vpc.hcl"
  expose = true
}

inputs = {
  create_nat_gateway  = true
  nat_product_version = 2
  nat_eip_count       = 1
  nat_subnet_key      = "private-a"

  public_subnets = {
    public-a = {
      name              = "prod-public-a"
      cidr_block        = "10.0.0.0/24"
      availability_zone = "ap-guangzhou-3"
    }
    public-b = {
      name              = "prod-public-b"
      cidr_block        = "10.0.1.0/24"
      availability_zone = "ap-guangzhou-4"
    }
  }

  private_subnets = {
    private-a = {
      name              = "prod-private-a"
      cidr_block        = "10.0.10.0/24"
      availability_zone = "ap-guangzhou-3"
    }
    private-b = {
      name              = "prod-private-b"
      cidr_block        = "10.0.11.0/24"
      availability_zone = "ap-guangzhou-4"
    }
  }
}
