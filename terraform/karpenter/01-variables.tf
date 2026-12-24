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