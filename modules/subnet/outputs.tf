
output "subnet_id" {
  value = aws_subnet.subnet.id
}

output "nat_id" {
  value = { for nat_enable, value in var.nat_enable : var.az => aws_nat_gateway.nat[nat_enable].id }
}