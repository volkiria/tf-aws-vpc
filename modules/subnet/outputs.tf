
output "availability_zone" {
  value = aws_subnet.this.availability_zone
}

output "subnet_id" {
  value = aws_subnet.this.id
}

output "route_table_id" {
  value = aws_route_table.this.id
}

output "nat_id" {
  value = { for nat_enable, value in var.nat_enable : var.az => aws_nat_gateway.this[nat_enable].id }
}