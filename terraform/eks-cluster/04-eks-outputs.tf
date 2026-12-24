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

output "command_to_configure_kubectl" {
  description = "Command to update local kubeconfig to connect to the EKS cluster"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${var.eks_cluster_name}"
}

output "eks_cluster_name" {
  value       = module.eks_cluster.eks_cluster_name
  description = "EKS cluster name"
}

# EKS Cluster API server endpoint
# used by kubectl and external tools to communicate with the cluster
output "eks_cluster_endpoint" {
  value       = module.eks_cluster.eks_cluster_endpoint
  description = "EKS API Server endpoint"
}

output "eks_cluster_id" {
  value       = module.eks_cluster.eks_cluster_id
  description = "The id of the EKS cluster."
}

output "eks_cluster_arn" {
  value       = module.eks_cluster.eks_cluster_arn
  description = "The arn of the EKS cluster."
}

# to find supported EKS Addons based on EKS cluster version
output "eks_cluster_version" {
  value       = module.eks_cluster.eks_cluster_version
  description = "EKS Kubernetes version"
}

# output the EKS Cluster Certificate Authority data
# its needed when setting up kubeconfig or accessing EKS via API
output "eks_cluster_certificate_authority_data" {
  value       = module.eks_cluster.eks_cluster_certificate_authority_data
  description = "Base64 encoded CA certificate for kubectl config"
  sensitive   = true
}

output "ecr_repo_arn" {
  value       = module.eks_cluster.ecr_repo_arn
  description = "ECR repo arn to be used in Github Actions role"
}
