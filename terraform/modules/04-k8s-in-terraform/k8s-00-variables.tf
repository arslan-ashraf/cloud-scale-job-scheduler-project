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

variable "on_demand_nodepool_instance_families" {
  type = list(string)
  default = ["t2", "t3", "t3a"]
  description = "The EC2 instance families which Karpenter can provision for the on-demand nodepool."
}