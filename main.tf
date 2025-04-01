locals {
  nat_gateways        = { for subnet, parameters in var.public_subnets : "${var.region}${parameters.az}" => module.public_subnets[subnet].nat_id["${var.region}${parameters.az}"] if parameters.create_nat }
  default_nat_gateway = length(local.nat_gateways) > 0 ? local.nat_gateways[keys(local.nat_gateways)[0]] : null
}

resource "aws_vpc" "this" {
  cidr_block       = var.vpc_cidr
  instance_tenancy = "default"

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

module "public_subnets" {
  source   = "./modules/subnet"
  for_each = var.public_subnets

  subnet_name           = "${var.vpc_name}-${each.value.subnet_name_suffix}-${each.value.az}"
  subnet_cidr           = each.value.subnet_cidr
  az                    = "${var.region}${each.value.az}"
  vpc_id                = aws_vpc.this.id
  subnet_type           = "public"
  nat_enable            = each.value.create_nat && var.disable_internet_gateway != true ? { enable = true } : {}
  disable_default_route = var.disable_internet_gateway ? true : false
  igw_id                = var.disable_internet_gateway ? null : aws_internet_gateway.this[0].id
  tags                  = var.tags
}

module "private_subnets" {
  source   = "./modules/subnet"
  for_each = var.private_subnets

  subnet_name           = "${var.vpc_name}-${each.value.subnet_name_suffix}-${each.value.az}"
  subnet_cidr           = each.value.subnet_cidr
  az                    = "${var.region}${each.value.az}"
  vpc_id                = aws_vpc.this.id
  subnet_type           = "public"
  disable_default_route = each.value.default_gateway == "disabled" || local.default_nat_gateway == null ? true : false
  nat_id                = lookup(local.nat_gateways, "${var.region}${each.value.nat_az}", local.default_nat_gateway)
}