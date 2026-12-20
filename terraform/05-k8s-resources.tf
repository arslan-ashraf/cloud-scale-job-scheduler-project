module "k8s_resources" {
  source            = "./modules/04-k8s-in-terraform"
  eks_cluster_name  = var.eks_cluster_name
  karpenter_version = var.karpenter_version

  eks_cluster_endpoint                   = module.eks_cluster.eks_cluster_endpoint
  eks_cluster_certificate_authority_data = module.eks_cluster.eks_cluster_certificate_authority_data
  karpenter_node_role_arn = module.karpenter.karpenter_node_role_arn
}