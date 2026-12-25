locals {
  enable_regional_nat  = var.enable_regional_nat && var.disable_internet_gateway != true ? { enabled = true } : {}
  regional_nat_gateway = { for index, parameters in aws_nat_gateway.regional : "regional" => aws_nat_gateway.regional["enabled"].id }
  nat_gateways         = var.disable_internet_gateway == true ? {} : merge(local.regional_nat_gateway, { for subnet, parameters in var.public_subnets : "${var.region}${parameters.az}" => module.public_subnets[subnet].nat_id["${var.region}${parameters.az}"] if parameters.create_nat })
  nat_exists           = length(local.nat_gateways) > 0 == true
  default_nat_gateway  = local.nat_exists == false || var.disable_internet_gateway == true ? null : lookup(local.nat_gateways, "regional", local.nat_gateways[keys(local.nat_gateways)[0]])
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  instance_tenancy     = "default"
  enable_dns_hostnames = var.enable_dns_hostnames

  tags = merge(
    var.tags,
    {
      Name = var.vpc_name
    }
  )
}

resource "aws_internet_gateway" "this" {
  count = var.disable_internet_gateway ? 0 : 1

  vpc_id = aws_vpc.this.id

  tags = merge(
    var.tags,
    {
      Name = "${var.vpc_name}-igw"
    }
  )
}

resource "aws_nat_gateway" "regional" {
  for_each          = local.enable_regional_nat
  vpc_id            = aws_vpc.this.id
  availability_mode = "regional"

  tags = merge(
    var.tags,
    {
      Name = "${var.vpc_name}-nat"
    }
  )

  depends_on = [aws_internet_gateway.this]
}

module "public_subnets" {
  source   = "./modules/subnet"
  for_each = var.public_subnets

  subnet_name          = "${var.vpc_name}-${each.value.subnet_name_suffix}-${each.value.az}"
  subnet_cidr          = each.value.subnet_cidr
  az                   = "${var.region}${each.value.az}"
  vpc_id               = aws_vpc.this.id
  subnet_type          = "public"
  nat_enable           = each.value.create_nat && var.disable_internet_gateway != true ? { enabled = true } : {}
  default_route_enable = var.disable_internet_gateway ? {} : { enabled = true }
  igw_id               = var.disable_internet_gateway ? null : aws_internet_gateway.this[0].id
  tags                 = var.tags
}

module "private_subnets" {
  source   = "./modules/subnet"
  for_each = var.private_subnets

  subnet_name          = "${var.vpc_name}-${each.value.subnet_name_suffix}-${each.value.az}"
  subnet_cidr          = each.value.subnet_cidr
  az                   = "${var.region}${each.value.az}"
  vpc_id               = aws_vpc.this.id
  subnet_type          = "private"
  default_route_enable = each.value.default_gateway == "nat" && local.nat_exists ? { enabled = true } : {}
  nat_id               = lookup(local.nat_gateways, "${var.region}${each.value.nat_az}", local.default_nat_gateway)
  tags                 = var.tags
}