resource "aws_eks_cluster" "main_eks_cluster" {
  name     = var.eks_cluster_name
  version  = var.kubernetes_version
  role_arn = aws_iam_role.eks_cluster_role.arn

  # VPC configuration for control plane networking
  vpc_config {
    # subnets where EKS control plane ENIs will be placed (should be private)
    subnet_ids = var.private_subnet_ids

    # allow access to private endpoint (inside VPC)
    endpoint_private_access = var.cluster_endpoint_private_access

    # allow access to public endpoint (from internet, controlled via CIDRs)
    endpoint_public_access = var.cluster_endpoint_public_access

    # list of CIDRs allowed to reach the public endpoint
    public_access_cidrs = var.cluster_endpoint_public_access_cidrs
  }

  # enable EKS control plane logging for visibility and debugging
  enabled_cluster_log_types = [
    "api",               # API server audit logs
    "audit",             # Kubernetes audit logs
    "authenticator",     # Authenticator logs for IAM auth
    "controllerManager", # Logs for controller manager
    "scheduler"          # Logs for pod scheduling
  ]

  access_config {
    authentication_mode                         = "API_AND_CONFIG_MAP" # 
    bootstrap_cluster_creator_admin_permissions = true
  }

  # CRITICAL: Always use depends_on for the policy attachment. 
  # If the attachment isn't fully created first, cluster provisioning will fail.
  # If deleted before the cluster during a destroy, EKS won't be able to clean up security groups.
  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy,
    aws_iam_role_policy_attachment.eks_vpc_resource_controller_policy
  ]

  tags = { Name = var.eks_cluster_name }
}