module "vpc_network" {
  source                  = "./modules/network"
  vpc_config              = var.vpc_config
  public_subnet_config    = var.public_subnet_config
  private_subnet_config   = var.private_subnet_config
  ec2_nat_instance_config = var.ec2_nat_instance_config
  nat_instance_count      = var.nat_instance_count
}


# module "vpc_network" {
#   source = "./modules/network"

# vpc_config = {
#   cidr_block = "10.0.0.0/16"
#   name       = "EKS_WORKER_NODES_VPC" # tag name
# }

# subnet_config = {
#   # subnets a and b are private for hosting EKS worker nodes
#   private_subnet_a = {
#     cidr_block = "10.0.0.0/24"
#     public     = false
#     AZ         = "us-east-1a"
#   }
#   private_subnet_b = {
#     cidr_block = "10.0.1.0/24"
#     public     = false
#     AZ         = "us-east-1b"
#   }

#   # subnet c is public, it is for hosting public facing resources
#   # such as Load Balancers and NAT Gateways/Instances
#   public_subnet_c = {
#     cidr_block                      = "10.0.10.0/24"
#     AZ                              = "us-east-1a"
#     public                          = true
#     contains_NAT_instance           = true
#     contains_external_load_balancer = true
#     contains_internal_load_balancer = false
#   }

#   # subnet d is public, it is for hosting public facing resources
#   # such as Load Balancers which require at least two AZs
#   public_subnet_d = {
#     cidr_block                      = "10.0.11.0/24"
#     AZ                              = "us-east-1b"
#     public                          = true
#     contains_NAT_instance           = false
#     contains_external_load_balancer = true
#     contains_internal_load_balancer = false
#   }

# }

#   ec2_nat_instance_config = {
#     instance_type     = "t3a.medium"
#     availability_zone = "us-east-1a"
#     subnet_index      = 0
#   }
# }