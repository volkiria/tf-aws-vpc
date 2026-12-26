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
    tgw_map_key         = optional(string, null)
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

variable "tgw_map" {
  description = "The map of TGWs that need to be attached to the VPC; where the key is a unique index of the TGW in a map and the value is referring TGW ID and flag indicating weather this is the default TGW"
  type = map(object({
    tgw_id  = string
    default = optional(bool, false)
  }))
  default = {}
}

variable "tgw_subnets" {
  description = "The map of the isolated subnets to only host TGW attachment interfaces to the VPC" # Best practice for TGW attachments
  type = map(object({
    subnet_name_suffix = optional(string, "tgw")
    subnet_cidr        = string
    az                 = string
  }))
  default = {}
}
