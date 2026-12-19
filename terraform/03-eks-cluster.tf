module "eks_cluster" {
  source           = "./modules/eks-cluster"
  eks_cluster_name = var.eks_cluster_name
  vpc_id           = module.vpc_network.outputs.vpc_id
}