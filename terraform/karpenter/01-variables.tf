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

variable "on_demand_nodepool_instance_families" {
  type        = list(string)
  default     = ["t2", "t3", "t3a"]
  description = "The EC2 instance families which Karpenter can provision for the on-demand nodepool."
}

variable "on_demand_nodepool_instance_sizes" {
  type        = list(string)
  default     = ["micro", "small", "medium"]
  description = "The EC2 instance sizes which Karpenter can provision for the on-demand nodepool."
}

variable "nodepool_availability_zones" {
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
  description = "The AZs in which Karpenter will provision nodepool EC2 instances."
}

variable "cluster_wide_num_vCPUS_max_limit" {
  type        = string
  default     = "50"
  description = "The maximum number of vCPUs that can be provisioned by Karpenter, e.g. t3.medium is 4 vCPUs."
}

variable "karpenter_consolidation_policy" {
  type        = string
  default     = "WhenEmptyOrUnderutilized"
  description = "The policy that Karpenter uses to determine when to scale down, requires time in seconds."
}

variable "karpenter_consolidate_after_in_seconds" {
  type        = string
  default     = "30s"
  description = "The amount of time in seconds that Karpenter waits when its consolidation policy kicks in and stays breached."
}

variable "deployment_phase" {
  type        = string
  default     = "eks"  # eks or k8s-resource
  description = "This variable determines the order in which to run the Terraform config"
}