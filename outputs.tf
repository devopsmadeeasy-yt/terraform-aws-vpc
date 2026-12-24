output "vpc_id" {
  description = "VPC ID for dependent tutorial stacks."
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Public subnets in the configured AZ order."
  value       = [aws_subnet.public_a.id, aws_subnet.public_b.id]
}

output "private_subnet_ids" {
  description = "Isolated private subnets in the configured AZ order."
  value       = [aws_subnet.private_a.id, aws_subnet.private_b.id]
}

output "public_route_table_id" {
  value = aws_route_table.public.id
}

output "private_route_table_id" {
  value = aws_route_table.private.id
}
