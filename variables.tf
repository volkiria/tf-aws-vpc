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

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames resolutions"
  type        = bool
  default     = true
}

variable "disable_internet_gateway" {
  description = "Disable Internet Gateway"
  type        = bool
  default     = false
}

variable "enable_regional_nat" {
  description = "Enable a regional NAT gateway (explicit configuration for the subnet takes preference for smooth migration)"
  type        = bool
  default     = false
}

variable "public_subnets" {
  description = "The map of public subnets to be created in the VPC"
  type = map(object({
    subnet_name_suffix    = string
    subnet_cidr           = string
    az                    = string
    create_nat            = optional(bool, false)
    auto_assign_public_ip = optional(bool, false)
    tags                  = optional(map(string), {})
  }))
  default = {}
}

variable "private_subnets" {
  description = "The map of the private subnets to be created in the VPC"
  type = map(object({
    subnet_name_suffix = string
    subnet_cidr        = string
    az                 = string
    default_gateway    = optional(string, "disabled")
    nat_az             = optional(string, "")
    tgw_map_key        = optional(string, "")
    tags               = optional(map(string), {})
  }))
  default = {}
  validation {
    condition = alltrue(
      [for subnet in keys(var.private_subnets) : contains(["nat", "tgw", "disabled"], var.private_subnets[subnet].default_gateway)]
    )
    error_message = "Valid values for var: default_route are (nat, tgw, disabled)."
  }
}

variable "tgw_map" {
  description = "The map of TGW IDs that need to be attached to the VPC; where the key is a unique index of the TGW and the values are TGW ID and default flag"
  type = map(object({
    tgw_id  = string
    default = optional(bool, false)
  }))
  default = {}
  validation {
    condition     = length([for tgw in keys(var.tgw_map) : true if var.tgw_map[tgw].default]) == 1 || length(var.tgw_map) == 0
    error_message = "If any TGWs are defined in the map, there should be strictly 1 TGW in the map defined as default"
  }
}

variable "tgw_subnets" {
  description = "The map of the isolated subnets to only host TGW attachment interfaces to the VPC" # Best practice for TGW attachments
  type = map(object({
    subnet_name_suffix = optional(string, "tgw")
    subnet_cidr        = string
    az                 = string
    tags               = optional(map(string), {})
  }))
  default = {}
  validation {
    condition     = (length(var.tgw_map) > 0 && length(var.tgw_subnets) > 0) || length(var.tgw_map) == 0
    error_message = "If any TGWs are defined in the map, there should be dedicated TGW subnets configured as well (one for each AZ)"
  }
}

variable "tags" {
  description = "The map of tags to be assigned to resources"
  type        = map(string)
  default     = {}
}


