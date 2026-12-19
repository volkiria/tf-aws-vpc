variable "region" {
  description = "The AWS region"
  type        = string
}

variable "vpc_name" {
  description = "The name of the VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "The CIDR range to be assigned to VPC"
  type        = string
}

variable "public_subnets" {
  description = "The map of public subnets to be created in the VPC"
  type = map(object({
    subnet_name_suffix = string
    subnet_cidr        = string
    az                 = string
    create_nat         = optional(bool, false)
    auto_assign_pub_ip = optional(bool, false)
  }))
  default = {}
}

variable "private_subnets" {
  description = "The map of the private subnets to be created in the VPC"
  type = map(object({
    subnet_name_suffix = string
    subnet_cidr        = string
    az                 = string
    default_gateway    = optional(string, null)
    nat_az             = optional(string, null)
    tgw_att_id         = optional(string, null)
  }))
  default = {}
}

variable "disable_internet_gateway" {
  description = "Disable Internet Gateway"
  type        = bool
  default     = false
}

variable "tags" {
  description = "The map of tags to be assigned to resources"
  type        = map(string)
  default     = {}
}

variable "enable_regional_nat" {
  description = "Enable a regional NAT gateway (explicit configuration for the subnet takes preference for smooth migration)"
  type        = bool
  default     = false
}