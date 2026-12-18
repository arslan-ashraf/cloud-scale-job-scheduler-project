locals {
  public_subnets = {
    for key, config in var.subnet_config : key => config if config.public == true
  }

  private_subnets = {
    for key, config in var.subnet_config : key => config if config.public == false
  }

  public_subnets_for_NAT_instance = {
    for key, config in var.subnet_config :
    key => config if config.public == true &&
    config.contains_NAT_instance == true
  }
}

# local.public_subnets pulls out exactly as listed in *.tfvars files,
# it looks as following after being populated:
# public_subnets = {
#   public_subnet_a = {
#     cidr_block                      = "10.0.1.0/24"
#     public                          = true
#     AZ                              = "us-east-1a"
#     contains_NAT_instance           = true
#     contains_external_load_balancer = true
#     contains_internal_load_balancer = false
#   }
#   public_subnet_c = {
#     cidr_block                      = "10.0.3.0/24"
#     public                          = true
#     AZ                              = "us-east-1c"
#     contains_NAT_instance           = false
#     contains_external_load_balancer = true
#     contains_internal_load_balancer = false
#   }
# }

data "aws_availability_zones" "AZs" {
  state = "available"
}

resource "aws_vpc" "main_vpc" {
  cidr_block = var.vpc_config.cidr_block
  tags       = { Name = var.vpc_config.name }
}

resource "aws_internet_gateway" "igw_for_main_vpc" {
  vpc_id = aws_vpc.main_vpc.id
  tags   = { Name = "igw_for_main_vpc" }
}

resource "aws_subnet" "public_subnets" {
  for_each          = var.subnet_config
  vpc_id            = aws_vpc.main_vpc.id
  availability_zone = each.value.AZ
  cidr_block        = each.value.cidr_block

  tags = merge(
    {
      Name = each.key
    },
    each.value.contains_external_load_balancer == true ? {
      "kubernetes.io/role/elb" = 1 # required tag for load balancer
    } : {},
    each.value.contains_internal_load_balancer == true ? {
      "kubernetes.io/role/internal-elb" = 1 # required tag for load balancer
    } : {},
    each.value.public == false ? {
      # this tag is required to launch EC2 instances in private subnets
      # with a custom launch template, otherwise EKS launches
      # EC2 instances with its own default template and security groups
      "kubernetes.io/cluster/${var.eks_cluster_name}" = "owned" # or shared
    } : {}
  )

  lifecycle {
    precondition {
      condition     = contains(data.aws_availability_zones.AZs.names, each.value.AZ)
      error_message = "Invalid AZ provided: only allowed AZs [${join(", ", data.aws_availability_zones.AZs.names)}]."
    }
  }
}


resource "aws_subnet" "private_subnets" {
  for_each          = var.subnet_config
  vpc_id            = aws_vpc.main_vpc.id
  availability_zone = each.value.AZ
  cidr_block        = each.value.cidr_block

  tags = merge(
    {
      Name = each.key
    },
    each.value.contains_external_load_balancer == true ? {
      "kubernetes.io/role/elb" = 1 # required tag for load balancer
    } : {},
    each.value.contains_internal_load_balancer == true ? {
      "kubernetes.io/role/internal-elb" = 1 # required tag for load balancer
    } : {},
    each.value.public == false ? {
      # this tag is required to launch EC2 instances in private subnets
      # with a custom launch template, otherwise EKS launches
      # EC2 instances with its own default template and security groups
      "kubernetes.io/cluster/${var.eks_cluster_name}" = "owned" # or shared
    } : {}
  )

  lifecycle {
    precondition {
      condition     = contains(data.aws_availability_zones.AZs.names, each.value.AZ)
      error_message = "Invalid AZ provided: only allowed AZs [${join(", ", data.aws_availability_zones.AZs.names)}]."
    }
  }
}


###################################################################
############### ROUTE TABLE FOR PUBLIC SUBNETS ####################
###################################################################

resource "aws_route_table" "route_table_for_public_subnets" {
  vpc_id = aws_vpc.main_vpc.id

  route {
    # destination
    cidr_block = "0.0.0.0/0"

    # target (internet gateway) used to get to destination (cidr_block)
    gateway_id = aws_internet_gateway.igw_for_main_vpc.id
  }

  tags = { Name = "route_table_for_public_subnets" }
}

# note: a subnet can only be attached to a single route table
# hence, one route table, multiple possible subnets
resource "aws_route_table_association" "rtb_public_subnets_assoc" {
  # as listed at the top of file
  for_each = local.public_subnets

  subnet_id      = aws_subnet.subnets_in_main_vpc[each.key].id
  route_table_id = aws_route_table.route_table_for_public_subnets.id
}

###################################################################
############### ROUTE TABLE FOR PRIVATE SUBNETS ###################
###################################################################

# route all outbound private subnet EC2 traffic to the NAT Gateway
resource "aws_route_table" "route_table_for_private_subnets" {
  vpc_id = aws_vpc.main_vpc.id

  route {
    # destination
    cidr_block = "0.0.0.0/0"

    # target (NAT instance) used to get to destination (cidr_block)
    network_interface_id = aws_instance.nat_instance.primary_network_interface_id
  }

  tags = { Name = "route_table_for_private_subnets" }
}

# note: a subnet can only be attached to a single route table
# hence, one route table, multiple possible subnets
resource "aws_route_table_association" "rtb_private_subnets_assoc" {
  # as listed at the top of file
  for_each = local.private_subnets

  subnet_id      = aws_subnet.subnets_in_main_vpc[each.key].id
  route_table_id = aws_route_table.route_table_for_private_subnets.id
}