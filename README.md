# VPC module

Terraform module that creates VPC with a set of public and private subnets.
The following resources can be created:
- VPC
- Internet gateway (if not disables)
- set of public subnets with their routing tables; NAT gateways could be created if enabled
- set of private or isolated subnets with their routing tables 


## Usage

### 

```hcl
module "vpc" {
  source = "tf-aws-vpc"

  region = "us-east-1"
  vpc_name = "app-prod"
  vpc_cidr = "10.10.0.0/16"
  
  public_subnets = {
    public-1 = {
      az = "a"
      subnet_name_suffix = "public"
      subnet_cidr = "10.10.1.0/24"
      create_nat = true
    }
    
    public-2 = {
      az = "b"
      subnet_name_suffix = "public"
      subnet_cidr = "10.10.2.0/24"
      create_nat = true
    }
  }
  
  private_subnets = {
    "private-a" = {
      az = "a"
      subnet_name_suffix = "private"
      subnet_cidr = "10.10.3.0/24"
      default_gateway = "nat"
      nat_az = "a"
    }
    
    "private-b" = {
      az = "b"
      subnet_name_suffix = "private"
      subnet_cidr = "10.10.4.0/24"
      default_gateway = "nat"
      nat_az = "b"
    }
  }
  tags = {}
  disable_internet_gateway = false
}
```

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.10 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.93 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.93 |

## Modules

No external modules.

## Resources

| Name                                                                                                                                    | Type      |
|-----------------------------------------------------------------------------------------------------------------------------------------|-----------|
| [aws_vpc.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc)                                         | resource  |
| [aws_internet_gateway.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway)               | resource  |
| [aws_subnet.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet)                                   | resource  |
| [aws_eip.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eip)                                         | resource  |
| [aws_nat_gateway.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/nat_gateway)                         | resource  |
| [aws_route_table.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table)                         | resource  |
| [aws_route.default_route_ipv4](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route)                       | resource  |
| [aws_route_table_association.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource  |

## Inputs

| Name                                                        | Description                                                                                                                                                                                       | Type          | Default | Required |
|-------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------|--------|:--------:|
| [region](#input_region)                                     | The AWS region where resources will be created                                                                                                                                                    | `string`      | n/a    |   yes    |
| [vpc_name](#input_vpc_name)                                 | The name of the VPC                                                                                                                                                                               | `string`      | n/a    |   yes    |
| [vpc_cidr](#input_vpc_cidr)                                 | The CIDR range to be assigned to VPC                                                                                                                                                              | `string`      | n/a    |   yes    |
| [disable_internet_gateway](#input_disable_internet_gateway) | Flag that indicates if Internet Gateway should or should not be created. If set to `true` then default gateway for public subnets will not be created as well as NAT gateway will not be created. | `bool`        | `false` |    no    |
| [enable_regional_nat](#enable_regional_nat) | Flag that indicates if regional NAT needs to be created. Currently only automatic mode is supported. | `bool`        | `false` |    no    |
| [public_subnets](#input_public_subnets)                     | The map of public subnets to be created in the VPC                                                                                                                                                | `map(object)` | `{}`   |    no    |
| [private_subnets](#input_private_subnets)                   | The map of private subnets to be created in the VPC                                                                                                                                               | `map(object)` | `{}`   |    no    |
| [tags](#input_tags)                                         | The map of tags to be assigned to resources                                                                                                                                                       | `map(string)` | `{}`   |    no    |

### Inputs - public_subnets

The map of public subnets with respective parameters that are required to create a public subnet.
The following resources will be created for each public subnet:
- subnet
- route table (and RT will be associated to the subnet)
- default route for IPv4 pointing to the existing Internet Gateway (if there is no Internet Gateway attached to the VPC, the default route will not be created; the subnet will be isolated)
- NAT gateway if it was explicitly enabled (along with Elastic IP which is a requirement for NAT gateway)
```
map(object({
  subnet_name_suffix = string
  subnet_cidr = string
  az = string
  create_nat = optional(bool, false)
  auto_assign_public_ip = optional(bool, false)
}))
```
| Name                                                  | Description                                                                                                                                     | Type     | Default | Required |
|-------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------|----------|---------|:--------:|
| [subnet_name_suffix](#input_subnet_name_suffix)       | The suffix that will be appended to the VPC's name to generate a name for the subnet                                                            | `string` | n/a     |   yes    |
| [subnet_cidr](#input_subnet_cidr)                     | The CIDR range to be assigned to the subnet                                                                                                     | `string` | n/a     |   yes    |
| [az](#input_az)                                       | The letter suffix of the availability zone where subnet should be created                                                                       | `string` | n/a     |   yes    |
| [create_nat](#input_create_nat)                       | The flag that inticates if NAT gateway should be hosted in the subnet or not; will treated as false if Internet Gateway is disabled for the VPC | `bool`   | `false` |    no    |
| [auto_assign_public_ip](#input_auto_assign_public_ip) | The flag that inticates if Public IPs should be assignet automatically to the instance interfaces in this subnet or not                         | `bool`   | `false` |    no    |

Examples:
1. Create public subnet and host a NAT gateway in it
```
public subnets = {
  pub-1 = {
    az = "a"
    subnet_name_suffix = "public"
    subnet_cidr = "172.18.1.0/24"
    create_nat = true    
  }
}
```
2. Create public subnet and do not host a NAT gateway in it (create_nat could be set to false or could be omitted)
```
public subnets = {
  pub-2 = {
    az = "a"
    subnet_name_suffix = "public"
    subnet_cidr = "172.18.2.0/24" 
  }
}
```

### Inputs - private_subnets

The map of private (or isolated) subnets with respective parameters that are required to create a public subnet.
The following resources will be created for each private subnet:
- subnet
- route table (and RT will be associated to the subnet)
- If default_gateway is configured as `nat` then the default route for IPv4 will be created pointing to the existing NAT gateway in the same of other availability zone (if there is no NAT gateway available in the VPC, the default route will not be created; the subnet will be isolated)
- If default_gateway is configured as `nat` but nat_az was not configured explicitly or if there is no NAT gateway in the AZ configured as nat_az, then default NAT gateway will be used as default gateway (the first NAT gateway in the list of existing NAT gateways in the VPC)

```
map(object({
  subnet_name_suffix = string
  subnet_cidr = string
  az = string
  default_gateway = optional(string,"disabled")
  nat_az = optional(string, "")
}))
```
| Name                                                         | Description                                                                                                                                                                                                                                                                                                                     | Type          | Default  | Required |
|--------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------|----------|:--------:|
| [subnet_name_suffix](#input_subnet_name_suffix)              | The suffix that will be appended to the VPC's name to generate a name for the subnet                                                                                                                                                                                                                                            | `string`      | n/a      |   yes    |
| [subnet_cidr](#input_subnet_cidr)                                  | The CIDR range to be assigned to the subnet                                                                                                                                                                                                                                                                                     | `string`      | n/a      |   yes    |
| [az](#input_az)                                  | The letter suffix of the availability zone where subnet should be created                                                                                                                                                                                                                                                       | `string`      | n/a      |   yes    |
| [default_gateway](#input_default_gateway)  | Type of the default gateway to be used. Could be `nat` or `disabled`; other types could be added further. If the default_gateway is configured to `nat`but there is no NAT available in VPC, then default route will not be created.                                                                                            | `string`         | `"disabled"` |    no    |
| [nat_az](#input_nat_az)                      | The letter suffix of the availability zone where NAT is located that should be used as default gateway for the subnet. If there is no NAT gateway in the az configured as nat_az, the first NAT from the list will be used by default. The first NAT in the list will also be used if there is no value defined for the nat_az. | `string`  | `""`       |    no    |

Examples:
1. The private subnet that should use the NAT gateway in another availability zone, if there is no NAT gateway created in the same AZ.
```
private subnets = {
  prv-1 = {
    subnet_name_suffix = "private"
    subnet_cidr = "172.20.2.0/24"
    az = "c"
    default_gateway = "nat"
    nat_az = "b"
  }
}
```
2. The isolated subnet (default route will not be created)
```
private subnets = {
  iso-1 = {
    subnet_name_suffix = "isolated"
    subnet_cidr = "172.20.3.0/24"
    az = "c"
  }
}
```

### Inputs - enable_regional_nat

The approach implemented with the current version of the module is aiming a controlled migration from zonal NAT gateways to regional NAT gateway. When regional NAT gateway is enabled it will be created and assigned as the default. The change of the default route for the subnet to use regional NAT gateway will only be applied if subnet was configured to use default NAT gateway. Any explicit configuration that subnets have configured will override if the configured NAT gateway exists.

To migrate from zonal NAT to regional NAT for existing subnet, the "default_gateway" parameter for the subnet should be set to "nat", but "nat_az" should be either undefined or nat gateway for the particular AZ should not available. For smoth migration it is recommended to remove nat_az parameter from the subnet configuration.

Examples:
```
private subnets = {
  prv-1 = {
    subnet_name_suffix = "private"
    subnet_cidr = "172.20.2.0/24"
    az = "c"
    default_gateway = "nat"
  }
}
```

## Outputs

| Name                                | Description                                                                                                                                                                                                                                                                                                                     | Type          | Default  | Required |
|-------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------|----------|:--------:|
| [vpc_id](#vpc_id)                   | The suffix that will be appended to the VPC's name to generate a name for the subnet                                                                                                                                                                                                                                            | `string`      | n/a      |   yes    |
| [public_subnets](#public_subnets)   | The CIDR range to be assigned to the subnet                                                                                                                                                                                                                                                                                     | `string`      | n/a      |   yes    |
| [private_subnets](#private_subnets) | The letter suffix of the availability zone where subnet should be created                                                                                                                                                                                                                                                       | `string`      | n/a      |   yes    |
