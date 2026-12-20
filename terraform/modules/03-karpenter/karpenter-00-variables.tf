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

variable "karpenter_version" {
  type        = string
  default     = "1.8.2"
  description = "Karpenter version to be installed."
}

variable "karpenter_namespace" {
  type        = string
  default     = "kube-system"
  description = "The namespace in which Karpenter will be installed."
}