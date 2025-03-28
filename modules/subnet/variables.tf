variable "az" {
  description = "The AWS Availability Zone to place subnet in"
  type        = string
}


variable "subnet_name" {
  description = "The name of the VPC"
  type        = string
}

variable "subnet_cidr" {
  description = "The CIDR range to be assigned to VPC"
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC where subnet is created"
  type        = string
}

variable "nat_enable" {
  description = "The object that defined parameters of the NAT gateway to be created"
  type        = map(bool)
  default = {}
}

variable "nat_id" {
  description = "ID of the NAT to be used (for private subnets)"
  type        = string
  nullable = true
  default = null
}

variable "igw_id" {
  description = "ID of the Internet Gateway to be used as default gateway (for public subnets)"
  type        = string
  nullable = true
  default = null
}

variable "tgw_att_id" {
  description = "ID of the Transit Gateway attachment to be used as default gateway"
  type        = string
  nullable = true
  default = null
}

variable "disable_default_route" {
  description = "Flag that indicates that subnet should not have default route in the routing table"
  type        = bool
  default = false
}

variable "subnet_type" {
  description = "The type of subnet (public, private, isolated"
  type        = string
}

variable "tags" {
  description = "The map of tags to be assigned to resources"
  type        = map(string)
  default = {}
}


