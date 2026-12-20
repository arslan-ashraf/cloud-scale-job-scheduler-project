variable "eks_cluster_name" {
  type    = string
  default = "main_eks_cluster"
}

variable "eks_cluster_endpoint" {
  type = string
}

variable "eks_cluster_certificate_authority_data" {
  type = string
}

variable "karpenter_node_role_arn" {
  type = string
}