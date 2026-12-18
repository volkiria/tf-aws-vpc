module "vpc" {
  source = "../"

  region                   = var.region
  vpc_name                 = var.vpc_name
  vpc_cidr                 = var.vpc_cidr
  public_subnets           = var.public_subnets
  private_subnets          = var.private_subnets
  tags                     = var.tags
  disable_internet_gateway = var.disable_internet_gateway
  enable_regional_nat      = var.enable_regional_nat
}

