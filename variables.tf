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
    tags               = optional(map(string), {})
  }))
  default = {}
  validation {
    condition = alltrue(
      [for subnet in keys(var.private_subnets) : contains(["nat", "disabled"], var.private_subnets[subnet].default_gateway)]
    )
    error_message = "Valid values for var: default_route are (nat, disabled)."
  }
}

variable "tags" {
  description = "The map of tags to be assigned to resources"
  type        = map(string)
  default     = {}
}


