module "vpc_network" {
  source                  = "./modules/01-network"
  vpc_config              = var.vpc_config
  public_subnet_config    = var.public_subnet_config
  private_subnet_config   = var.private_subnet_config
  nat_instance_count      = var.nat_instance_count
  ec2_nat_instance_config = var.ec2_nat_instance_config
}