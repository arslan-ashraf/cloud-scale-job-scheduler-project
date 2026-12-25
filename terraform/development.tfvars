vpc_config = {
  cidr_block = "10.0.0.0/16"
  name       = "EKS_WORKER_NODES_VPC" # tag name
}

public_subnet_config = {
  # for hosting public facing resources such as Load Balancers and NAT Gateways/Instances
  public_subnet_1 = {
    cidr_block                      = "10.0.0.0/24"
    AZ                              = "us-east-1a"
    contains_NAT_instance           = true
    contains_external_load_balancer = true
  }

  # for hosting public facing resources such as Load Balancers which
  # require at least two AZs
  public_subnet_2 = {
    cidr_block                      = "10.0.1.0/24"
    AZ                              = "us-east-1b"
    contains_NAT_instance           = false
    contains_external_load_balancer = true
  }

}

private_subnet_config = {
  # for hosting EKS worker nodes
  private_subnet_1 = {
    cidr_block = "10.0.10.0/24"
    AZ         = "us-east-1a"
  }
  private_subnet_2 = {
    cidr_block = "10.0.11.0/24"
    AZ         = "us-east-1b"
  }
}


nat_instance_count = 1

ec2_nat_instance_config = {
  nat_instance_1 = {
    instance_type     = "t3a.medium"
    availability_zone = "us-east-1a"
    subnet_name       = "public_subnet_1"
  }

  # nat_instance_2 = {
  #   instance_type     = "t3a.medium"
  #   availability_zone = "us-east-1b"
  #   subnet_name       = "public_subnet_2"
  # }
}

worker_node_instance_type = "t3a.medium" # or t3.medium

node_capacity_type = "ON_DEMAND"

node_disk_size = 20

eks_num_nodes_desired = 1

eks_num_nodes_min = 1

eks_num_nodes_max = 2

karpenter_version = "1.15.5"

karpenter_consolidation_policy = "WhenEmptyOrUnderutilized"

karpenter_consolidate_after_in_seconds = "30s"

cluster_wide_num_vCPUS_max_limit = "50"