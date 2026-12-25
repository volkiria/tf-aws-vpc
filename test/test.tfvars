vpc_name                 = "vpc-test"
vpc_cidr                 = "10.0.0.0/16"
region                   = "eu-west-1"
disable_internet_gateway = true
enable_regional_nat      = false

tags = {
  purpose = "test"
}

# public_subnets = {
#   pub1 = {
#     az                 = "a"
#     subnet_name_suffix = "public"
#     subnet_cidr        = "10.0.1.0/24"
#     create_nat         = false
#   }
#   pub2 = {
#     az                 = "b"
#     subnet_name_suffix = "public"
#     subnet_cidr        = "10.0.2.0/24"
#     create_nat         = false
#   }
# }

tgw_subnets = {
  tgw1 = {
    az                 = "a"
    subnet_name_suffix = "tgw"
    subnet_cidr        = "10.0.101.0/28"
  }
  tgw2 = {
    az                 = "b"
    subnet_name_suffix = "tgw"
    subnet_cidr        = "10.0.101.16/28"
  }
}

# tgw_map = {
#   "default" = { tgw_id = "tgw-123456789", default = true }
# }


private_subnets = {
  "private-a" = {
    az                 = "a"
    subnet_name_suffix = "private"
    subnet_cidr        = "10.0.3.0/24"
    default_gateway    = "tgw"
    # nat_az             = "a"
  }
  "private-b" = {
    az                 = "b"
    subnet_name_suffix = "private"
    subnet_cidr        = "10.0.4.0/24"
    default_gateway    = "tgw"
    # nat_az             = "b"
  }
}

