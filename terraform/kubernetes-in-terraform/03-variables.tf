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

variable "spot_nodepool_instance_families" {
  type        = list(string)
  default     = ["t3", "t3a", "t2", "c5", "c5a", "c6a", "c6i", "c7i", "c7g", "m7i"]
  description = "The EC2 instance families which Karpenter can provision for the spot nodepool."
}

variable "spot_nodepool_instance_sizes" {
  type        = list(string)
  default     = ["micro", "small", "medium", "large"]
  description = "The EC2 instance sizes which Karpenter can provision for the spot nodepool."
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