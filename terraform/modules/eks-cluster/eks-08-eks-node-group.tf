resource "aws_eks_node_group" "eks_worker_nodes" {
  cluster_name    = aws_eks_cluster.main_eks_cluster.name
  node_group_name = "main-eks-cluster-node-group"
  node_role_arn   = aws_iam_role.eks_node_group_role.arn

  subnet_ids = var.private_subnet_ids

  scaling_config {
    desired_size = var.eks_num_nodes_desired
    min_size     = var.eks_num_nodes_min
    max_size     = var.eks_num_nodes_max
  }

  # ami_type       = "AL2_x86_64" # Default Amazon Linux 2 EKS AMI

  # Reference the Custom Launch Template
  launch_template {
    id      = aws_launch_template.eks_worker_nodes_config.id
    version = aws_launch_template.eks_worker_nodes_config.latest_version
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.ecr_read_only_policy,
    aws_vpc_endpoint.interface_endpoints
  ]
}