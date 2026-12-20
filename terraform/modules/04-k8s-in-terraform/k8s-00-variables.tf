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

variable "on_demand_nodepool_instance_sizes" {
  type = list(string)
  default = ["micro", "small", "medium"]
  description = "The EC2 instance sizes which Karpenter can provision for the on-demand nodepool."
}

variable "nodepool_availability_zones" {
  type = list(string)
  default = ["us-east-1a", "us-east-1b"]
  description = "The AZs in which Karpenter will provision nodepool EC2 instances."
}

variable "on_demand_nodepool_instance_families" {
  type = string
  default = "50"
  description = "The maximum number of vCPUs that can be provisioned by Karpenter, e.g. t3.medium is 4 vCPUs."
}