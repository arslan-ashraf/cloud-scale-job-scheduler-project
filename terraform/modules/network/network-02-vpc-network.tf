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
  for_each          = var.public_subnet_config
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
    each.value.contains_NAT_instance == true ? {
      contains_NAT_instance = true
    } : { contains_NAT_instance = false }
  )

  lifecycle {
    precondition {
      condition     = contains(data.aws_availability_zones.AZs.names, each.value.AZ)
      error_message = "Invalid AZ provided: only allowed AZs [${join(", ", data.aws_availability_zones.AZs.names)}]."
    }
  }
}


resource "aws_subnet" "private_subnets" {
  for_each          = var.private_subnet_config
  vpc_id            = aws_vpc.main_vpc.id
  availability_zone = each.value.AZ
  cidr_block        = each.value.cidr_block

  tags = merge(
    {
      Name = each.key
    },
    each.value.contains_internal_load_balancer == true ? {
      "kubernetes.io/role/internal-elb" = 1 # required tag for load balancer
    } : {},
    {
      # this tag is required to launch EC2 instances in private subnets
      # with a custom launch template, otherwise EKS launches
      # EC2 instances with its own default template and security groups
      "kubernetes.io/cluster/${var.eks_cluster_name}" = "owned" # or shared
    }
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
  for_each       = aws_subnet.public_subnets
  subnet_id      = aws_subnet.public_subnets[each.key].id
  route_table_id = aws_route_table.route_table_for_public_subnets.id
}

###################################################################
############### ROUTE TABLE FOR PRIVATE SUBNETS ###################
###################################################################

# route all outbound private subnet EC2 traffic to the NAT Gateway/Instance
resource "aws_route_table" "route_table_for_private_subnets" {
  for_each = aws_instance.nat_instances
  vpc_id   = aws_vpc.main_vpc.id

  route {
    # destination
    cidr_block = "0.0.0.0/0"

    # target (NAT instance) used to get to destination (cidr_block)
    network_interface_id = aws_instance.nat_instances[each.key].primary_network_interface_id
  }

  tags = { Name = "route_table_for_private_subnets" }
}

# For example, suppose there are 2 route tables and 5 subnets, we want
# to wrap around the route tables using modulo:
# Subnet                  Route table
# subnet_1                route_table_1
# subnet_2                route_table_2
# subnet_3                route_table_1
# subnet_4                route_table_2
# subnet_5                route_table_1

locals {
  subnet_keys      = keys(aws_subnet.public_subnets)
  route_table_keys = keys(aws_route_table.route_table_for_private_subnets)

  subnet_route_table_map = {
    for idx, subnet_key in local.subnet_keys :
    subnet_key => local.route_table_keys[idx % length(local.route_table_keys)]
  }
}

# subnet_route_table_map looks something like this:
# subnet_route_table_map = {
#   public_subnet_1 = "route_table_1"
#   public_subnet_2 = "route_table_2"
#   public_subnet_3 = "route_table_1"
#   public_subnet_4 = "route_table_2"
#   public_subnet_5 = "route_table_1"
# }

# note: a subnet can only be attached to a single route table
# hence, one route table, multiple possible subnets
resource "aws_route_table_association" "rtb_private_subnets_assoc" {
  for_each       = local.subnet_route_table_map
  subnet_id      = aws_subnet.private_subnets[each.key].id
  route_table_id = aws_route_table.route_table_for_private_subnets[each.value].id
}

# note: a subnet can only be attached to a single route table
# hence, one route table, multiple possible subnets
# resource "aws_route_table_association" "rtb_private_subnets_assoc" {
#   for_each       = aws_subnet.private_subnets
#   subnet_id      = aws_subnet.private_subnets[each.key].id
#   route_table_id = aws_route_table.route_table_for_private_subnets[each.key].id
# }