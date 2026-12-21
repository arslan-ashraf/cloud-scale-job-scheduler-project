variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "vpc_config" {
  type = object({
    cidr_block = string
    name       = string
  })

  # ensures VPC CIDR block is valid with range between 16 and 24 bits
  validation {
    condition = (
      can(cidrnetmask(var.vpc_config.cidr_block)) &&
      tonumber(split("/", var.vpc_config.cidr_block)[1]) >= 16 &&
      tonumber(split("/", var.vpc_config.cidr_block)[1]) <= 24
    )
    error_message = "The vpc_cidr must be a valid IPv4 CIDR block with a netmask between /16 and /24."
  }
}

variable "public_subnet_config" {
  type = map(object({
    AZ                              = string
    cidr_block                      = string
    contains_NAT_instance           = optional(bool, false)
    contains_external_load_balancer = optional(bool, false)
  }))

  # ensures all provided CIDR blocks are valid
  validation {
    condition = alltrue([
      for config in values(var.public_subnet_config) : can(cidrnetmask(config.cidr_block))
    ])
    error_message = "CIDR Error: At least one of the privded CIDR blocks is invalid."
  }
}

variable "private_subnet_config" {
  type = map(object({
    AZ                              = string
    cidr_block                      = string
    contains_internal_load_balancer = optional(bool, false)
  }))

  # ensures all provided CIDR blocks are valid
  validation {
    condition = alltrue([
      for config in values(var.private_subnet_config) : can(cidrnetmask(config.cidr_block))
    ])
    error_message = "CIDR Error: At least one of the privded CIDR blocks is invalid."
  }
}

variable "nat_instance_count" {
  description = "Number of EC2 NAT instances to create (0 to 4)"
  type        = number
  default     = 1

  validation {
    condition = (
      var.nat_instance_count >= 1 &&
      var.nat_instance_count <= 4 &&
      floor(var.nat_instance_count) == var.nat_instance_count
    )
    error_message = "The nat_instance_count must be a whole number between 0 and 4."
  }
}

variable "ec2_nat_instance_config" {
  type = map(object({
    instance_type          = string
    availability_zone      = string
    subnet_name            = string
    key_name               = optional(string)
    associate_public_ip    = optional(bool, false)
    vpc_security_group_ids = optional(list(string), [])
  }))

  validation {
    condition     = length(var.ec2_nat_instance_config) == length(distinct([for config in var.ec2_nat_instance_config : config.availability_zone]))
    error_message = "Only one NAT instance can be provisioned in each Availability Zone."
  }

  validation {
    condition     = length(var.ec2_nat_instance_config) == var.nat_instance_count
    error_message = "The number of EC2 NAT instances passed in must equal nat_instance_count."
  }

  validation {
    condition     = length(var.ec2_nat_instance_config) > 0
    error_message = "You must define at least one EC2 NAT instance."
  }

  validation {
    condition     = length(var.ec2_nat_instance_config) <= 4
    error_message = "You can define a maximum of 4 EC2 NAT instances."
  }

  validation {
    condition = alltrue([
      for config in values(var.ec2_nat_instance_config)
      :
      contains(["us-east-1a", "us-east-1b", "us-east-1c"], config.availability_zone)
    ])
    error_message = "Only allowed AZs are: us-east-1a, us-east-1b, us-east-1c."
  }

  validation {
    condition = alltrue([
      for config in values(var.ec2_nat_instance_config) : contains(["t2.nano", "t3.nano", "t3a.medium"], config.instance_type)
    ])
    error_message = "Only t2.nano, t3.nano, t3a.medium instances are allowed."
  }
}

variable "eks_cluster_name" {
  type    = string
  default = "main_eks_cluster"
}

variable "cluster_endpoint_private_access" {
  description = "Whether to enable private access to EKS control plane endpoint"
  type        = bool
  default     = false
}

variable "cluster_endpoint_public_access" {
  description = "Whether to enable public access to EKS control plane endpoint"
  type        = bool
  default     = true
}

# EKS API Server is allowed to be reached from anywhere
variable "cluster_endpoint_public_access_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}


variable "kubernetes_version" {
  type    = string
  default = "1.37"
}

variable "worker_node_instance_type" {
  description = "List of EC2 instance types for the node group"
  type        = string
  default     = "t3a.medium" # or t3.medium
}

variable "node_capacity_type" {
  description = "Instance capacity type: ON_DEMAND or SPOT"
  type        = string
  default     = "ON_DEMAND"
}

# root volume size (GiB) for worker nodes
variable "node_disk_size" {
  description = "Minimum 20 GiB is required disk size for AL2023_x86_64_STANDARD ami-type for worker nodes"
  type        = number
  default     = 20 #  in GiB
}

variable "eks_num_nodes_desired" {
  description = "The desired number of worker nodes in EKS cluster."
  type        = number
  default     = 1
}

variable "eks_num_nodes_min" {
  description = "The minimum number of worker nodes in EKS cluster."
  type        = number
  default     = 1
}

variable "eks_num_nodes_max" {
  description = "The maximum number of worker nodes in EKS cluster."
  type        = number
  default     = 2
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