terraform {
  source = "${get_repo_root()}//vpc"
}

inputs = {
  vpc_name   = "tg-vpc"
  cidr_block = "10.0.0.0/16"

  public_subnets = {
    public-a = {
      name              = "public-a"
      cidr_block        = "10.0.0.0/24"
      availability_zone = "ap-guangzhou-3"
    }
  }

  private_subnets = {
    private-a = {
      name              = "private-a"
      cidr_block        = "10.0.10.0/24"
      availability_zone = "ap-guangzhou-3"
    }
  }

  create_nat_gateway = false
}
