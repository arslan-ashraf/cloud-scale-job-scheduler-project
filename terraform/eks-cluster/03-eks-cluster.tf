module "eks_cluster" {
  source                    = "./modules/02-eks-cluster"
  eks_cluster_name          = var.eks_cluster_name
  vpc_id                    = module.vpc_network.vpc_id
  vpc_cidr_block            = module.vpc_network.vpc_cidr_block
  private_subnet_ids        = module.vpc_network.private_subnet_ids
  private_route_table_ids   = module.vpc_network.private_route_table_ids
  worker_node_instance_type = var.worker_node_instance_type
  node_capacity_type        = var.node_capacity_type
  node_disk_size            = var.node_disk_size
  eks_num_nodes_desired     = var.eks_num_nodes_desired
  eks_num_nodes_min         = var.eks_num_nodes_min
  eks_num_nodes_max         = var.eks_num_nodes_max
}