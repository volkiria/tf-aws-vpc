locals {
  igw_id = var.igw_id
  tgw_att_id = var.igw_id == null ? var.tgw_att_id : null
  nat_id = var.igw_id == null && var.tgw_att_id == null ? var.nat_id : null
  no_default_gateway = local.igw_id == null && local.tgw_att_id == null && local.nat_id == null
  default_route_def = {
      igw_id = local.igw_id
      tgw_att_id = local.tgw_att_id
      nat_id = local.nat_id
  }
  default_route = var.disable_default_route || local.no_default_gateway ? {} : local.default_route_def
}

resource "aws_subnet" "subnet" {
  vpc_id     = var.vpc_id
  cidr_block = var.subnet_cidr
  availability_zone = var.az

tags = merge(
    var.tags,
    {
      SubnetType = var.subnet_type
      Name = var.subnet_name
    }
  )
}

resource "aws_eip" "nat" {
  for_each = var.nat_enable

  domain   = "vpc"

  tags = merge(
    var.tags,
    {
      Name = "${var.subnet_name}-nat-eip"
    }
  )
}

resource "aws_nat_gateway" "nat" {
  for_each = var.nat_enable

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.subnet.id

  tags = merge(
    var.tags,
    {
      Name = "${var.subnet_name}-nat"
    }
  )
}

resource "aws_route_table" "rt" {
  vpc_id = var.vpc_id

  tags = merge(
    var.tags,
    {
      Name = "${var.subnet_name}-rt"
    }
  )
}

resource "aws_route" "default_route_ipv4" {
  count = var.disable_default_route ? 0 : 1

  destination_cidr_block = "0.0.0.0/0"
  route_table_id              = aws_route_table.rt.id
  gateway_id   = local.default_route.igw_id
  transit_gateway_id = local.default_route.tgw_att_id
  nat_gateway_id = local.default_route.nat_id
}

resource "aws_route_table_association" "subnet" {
  subnet_id      = aws_subnet.subnet.id
  route_table_id = aws_route_table.rt.id
}