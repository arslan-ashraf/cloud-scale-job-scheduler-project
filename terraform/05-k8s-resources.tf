# module "k8s_resources" {
#   source                                 = "./modules/04-k8s-in-terraform"
#   eks_cluster_name                       = var.eks_cluster_name
#   on_demand_nodepool_instance_families   = var.on_demand_nodepool_instance_families
#   on_demand_nodepool_instance_sizes      = var.on_demand_nodepool_instance_sizes
#   nodepool_availability_zones            = var.nodepool_availability_zones
#   cluster_wide_num_vCPUS_max_limit       = var.cluster_wide_num_vCPUS_max_limit
#   karpenter_consolidation_policy         = var.karpenter_consolidation_policy
#   karpenter_consolidate_after_in_seconds = var.karpenter_consolidate_after_in_seconds
#   eks_cluster_endpoint                   = module.eks_cluster.eks_cluster_endpoint
#   eks_cluster_certificate_authority_data = module.eks_cluster.eks_cluster_certificate_authority_data
#   karpenter_node_role_arn                = module.karpenter.karpenter_node_role_arn
# }