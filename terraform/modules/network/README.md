# Network Module

This module creates a VPC, at least one public subnet and at least one private subnet, and an arbitrary number of NAT Instances in at least one of the public subnets chosen based on the `subnet_index` attribute in `ec2_nat_instance_config`.

Example usage:

```
# name can be anything, here we choose my_network_module
module "vpc_network_module" {
  source = "./modules/network"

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
      subnet_index      = 0
    }
  }
}
```