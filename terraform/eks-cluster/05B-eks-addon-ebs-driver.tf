data "aws_eks_addon_version" "ebs_csi_driver_default_verison" {
  addon_name         = "aws-ebs-csi-driver"
  kubernetes_version = var.kubernetes_version
}

# get latest EBS CSI Driver version compatible with EKS cluster's version
data "aws_eks_addon_version" "ebs_csi_driver_latest" {
  addon_name         = "aws-ebs-csi-driver"
  kubernetes_version = var.kubernetes_version
  most_recent        = true
}

resource "aws_eks_addon" "ebs_csi_driver" {
  cluster_name  = var.eks_cluster_name
  addon_name    = "aws-ebs-csi-driver"
  addon_version = data.aws_eks_addon_version.ebs_csi_driver_latest.version

  resolve_conflicts_on_create = "OVERWRITE" # concerning versions
  resolve_conflicts_on_update = "OVERWRITE" # concerning versions

  depends_on = [module.eks_cluster]
}