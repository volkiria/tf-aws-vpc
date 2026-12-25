data "aws_ec2_transit_gateway" "verify" { # The data source will fail if any TGW provided in vat.tgw_map does not exist
  for_each = var.tgw_map
  id = each.value.tgw_id
}