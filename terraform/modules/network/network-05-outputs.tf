output "vpc_id" {
  value       = aws_vpc.main_vpc.id
  description = "The ID of the VPC."
}

output "public_subnets" {
  value       = aws_subnet.public_subnets
  description = "Map of public subnet IDs and their AZs."
}

output "private_subnet_ids" {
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

output "NAT_instances_network_interface_id" {
  value       = [for instance in aws_instance.nat_instances : instance.primary_network_interface_id]
  description = "The Network Interface ID of all the NAT Instances."
}