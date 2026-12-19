# the outputs below are defined in the module's network-05-outputs.tf file

output "vpc_id" {
  value = module.vpc_network.vpc_id
}

output "public_subnets" {
  value       = module.vpc_network.public_subnets
  description = "Public subnets for ALB, NLB, etc."
}


output "private_subnets" {
  value       = module.vpc_network.private_subnets
  description = "Private subnets for EKS worker nodes."
}

output "NAT_instances_network_interface_id" {
  value       = module.vpc_network.NAT_instances_network_interface_id
  description = "The Network Interface ID of all the NAT Instances."
}