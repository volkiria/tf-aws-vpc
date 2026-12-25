output "vpc_id" {
  description = "The ID of the VPC created by the module"
  value       = aws_vpc.this.id
}

output "public_subnets" {
  description = "The map of public subnets created by the module referring their respective AZ"
  value       = { for subnet, parameters in module.public_subnets : parameters.subnet_id => parameters.availability_zone }
}

output "private_subnets" {
  description = "The map of private subnets created by the module referring their respective AZ"
  value       = { for subnet, parameters in module.private_subnets : parameters.subnet_id => parameters.availability_zone }
}

output "tgw_subnets" {
  description = "The map of dedicated subnets for TGW attachments created by the module referring their respective AZ"
  value       = { for subnet, parameters in module.tgw_subnets : parameters.subnet_id => parameters.availability_zone }
}