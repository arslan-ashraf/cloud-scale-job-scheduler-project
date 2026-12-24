# the outputs below are defined in the module's network-05-outputs.tf file

output "vpc_id" {
  value = module.vpc_network.vpc_id
}

output "public_subnet_ids" {
  value       = module.vpc_network.public_subnet_ids
  description = "Public subnet IDs for ALB, NLB, etc."
}

output "private_subnet_ids" {
  value       = module.vpc_network.private_subnet_ids
  description = "Private subnet IDs for EKS worker nodes."
}

output "private_route_table_ids" {
  value       = module.vpc_network.private_route_table_ids
  description = "IDs of private route tables."
}

output "NAT_instances_network_interface_id" {
  value       = module.vpc_network.NAT_instances_network_interface_id
  description = "The Network Interface ID of all the NAT Instances."
}