output "vpc_id" {
  value       = aws_vpc.main_vpc.id
  description = "The ID of the VPC"
}

output "public_subnets" {
  value       = aws_subnet.public_subnets
  description = "Map of public subnet IDs and their AZs"
}

output "private_subnets" {
  value       = aws_subnet.private_subnets
  description = "Map of private subnets and their AZs"
}


output "NAT_instance_network_interface_id" {
  value       = aws_instance.nat_instance[*].primary_network_interface_id
  description = "The Network Interface ID of all the NAT Instances."
}