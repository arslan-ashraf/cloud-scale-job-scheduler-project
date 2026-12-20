output "vpc_id" {
  value       = aws_vpc.main_vpc.id
  description = "The ID of the VPC."
}

output "vpc_cidr_block" {
  value       = aws_vpc.main_vpc.cidr_block
  description = "VPC cidr block."
}

output "public_subnets" {
  value       = aws_subnet.public_subnets
  description = "Map of public subnet IDs and their AZs."
}

output "public_subnet_ids" {
  value       = [for subnet in aws_subnet.public_subnets : subnet.id]
  description = "IDs of public subnets."
}

output "private_subnets" {
  value       = aws_subnet.private_subnets
  description = "Map of private subnets and their AZs."
}

output "private_subnet_ids" {
  value       = [for subnet in aws_subnet.private_subnets : subnet.id]
  description = "IDs of private subnets."
}

output "private_route_table_ids" {
  value       = [for rtb in aws_route_table.route_table_for_private_subnets : rtb.id]
  description = "IDs of private route tables."
}

output "NAT_instances_network_interface_id" {
  value       = [for instance in aws_instance.nat_instances : instance.primary_network_interface_id]
  description = "The Network Interface ID of all the NAT Instances."
}