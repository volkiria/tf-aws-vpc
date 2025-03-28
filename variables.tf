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
  type        = map(object({
        subnet_name_suffix = string
        subnet_cidr = string
        az = string
        create_nat = optional(bool, false)
        auto_assign_pub_ip = optional(bool, false)
  }))
  default     = {}
}

variable "private_subnets" {
  description = "The map of the private subnets to be created in the VPC"
  type        = map(object({
    subnet_name_suffix = string
    subnet_cidr = string
    az = string
    default_gateway = optional(string,"disabled")
    nat_az = optional(string, "")
    tgw_att_id = optional(string, null)
  }))
  default     = {}
  validation {
    condition = alltrue(
      [ for subnet in keys(var.private_subnets) : contains(["nat", "tgw", "disabled"],var.private_subnets[subnet].default_gateway) ]
    )
    error_message = "Valid values for var: default_route are (nat, tgw, disabled)."
  }
}


variable "disable_internet_gateway" {
  description = "Disable Internet Gateway"
  type        = bool
  default = false
}

variable "tags" {
  description = "The map of tags to be assigned to resources"
  type        = map(string)
  default = {}
}


