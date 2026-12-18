variable "eks_cluster_name" {
  type    = string
  default = "main_eks_cluster"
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
  default     = 0

  validation {
    condition = (
      var.nat_instance_count >= 0 &&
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
    subnet_index           = number # number used to pick subnet
    key_name               = optional(string)
    associate_public_ip    = optional(bool, false)
    vpc_security_group_ids = optional(list(string), [])
  }))

  default = {}

  validation {
    condition = alltrue([
      for config in values(var.ec2_nat_instance_config)
      :
      length(config.availability_zone) == length(distinct(config.availability_zone))
    ])
    error_message = "Only one NAT instance can be provisioned in each Availability Zone."
  }

  validation {
    condition     = length(var.ec2_nat_instance_config) == var.nat_instance_count
    error_message = "The number of EC2 NAT instances passed in must equal nat_instance_count."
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

  validation {
    condition = alltrue([
      for config in values(var.ec2_nat_instance_config) : contains(["ubuntu", "debian"], config.ami)
    ])
    error_message = "Only \"ubuntu\" and \"debian\" AMIs are allowed."
  }
}