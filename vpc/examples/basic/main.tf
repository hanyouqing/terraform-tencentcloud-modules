module "vpc" {
  source = "../.."

  vpc_name   = "basic-vpc"
  cidr_block = "10.10.0.0/16"

  public_subnets = {
    public-a = {
      name              = "basic-public-a"
      cidr_block        = "10.10.0.0/24"
      availability_zone = var.availability_zone
    }
  }

  private_subnets = {
    private-a = {
      name              = "basic-private-a"
      cidr_block        = "10.10.10.0/24"
      availability_zone = var.availability_zone
    }
  }

  create_nat_gateway = false
  project            = "examples"
  environment        = "basic"
}
