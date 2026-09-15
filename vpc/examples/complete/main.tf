module "vpc" {
  source = "../.."

  vpc_name   = "complete-vpc"
  cidr_block = "10.20.0.0/16"

  public_subnets = {
    public-a = {
      name              = "complete-public-a"
      cidr_block        = "10.20.0.0/24"
      availability_zone = var.availability_zones[0]
    }
    public-b = {
      name              = "complete-public-b"
      cidr_block        = "10.20.1.0/24"
      availability_zone = var.availability_zones[1]
    }
  }

  private_subnets = {
    private-a = {
      name              = "complete-private-a"
      cidr_block        = "10.20.10.0/24"
      availability_zone = var.availability_zones[0]
    }
    private-b = {
      name              = "complete-private-b"
      cidr_block        = "10.20.11.0/24"
      availability_zone = var.availability_zones[1]
    }
  }

  create_nat_gateway  = true
  nat_product_version = 2
  nat_eip_count       = 2
  nat_subnet_key      = "private-a"
  project             = "examples"
  environment         = "complete"
}
