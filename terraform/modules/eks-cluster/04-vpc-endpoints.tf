# to ensure that various EKS addons such as kube-proxy, coredns,
# vpc-cni and others will be downloaded from AWS-owned ECR
# registries, the private ECR endpoint is combined with the
# S3 gateway endpoint so that all addon installation traffic
# remains within the internal AWS network
resource "aws_vpc_endpoint" "s3_gateway_endpoint" {
  vpc_id            = aws_vpc.eks_vpc.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private_rt.id]
}


locals {
  aws_services = {
    "eks"      = "com.amazonaws.${var.aws_region}.eks"
    "eks_auth" = "com.amazonaws.${var.aws_region}.eks-auth" # pods can assume IAM roles through pod identiy agent
    "ec2"      = "com.amazonaws.${var.aws_region}.ec2"
    "ecr_api"  = "com.amazonaws.${var.aws_region}.ecr.api"
    "ecr_dkr"  = "com.amazonaws.${var.aws_region}.ecr.dkr"
    "sts"      = "com.amazonaws.${var.aws_region}.sts"

    # allows AWS Load Balancer Controller to provision internal ALBs or NLBs
    # "elasticloadbalancing" = "com.amazonaws.${var.aws_region}.elasticloadbalancing"

    # "logs"        = "com.amazonaws.${var.aws_region}.logs"          # cloudwatch logs
    # "autoscaling" = "com.amazonaws.${var.aws_region}.autoscaling"   # scale managed node groups, needed for karpenter
    # "ssm"         = "com.amazonaws.${var.aws_region}.ssm"           # connect to private nodes
    # "ssmessages"  = "com.amazonaws.${var.aws_region}.ssmessages"
    # "ec2messages" = "com.amazonaws.${var.aws_region}.ec2messages"
  }
}

resource "aws_vpc_endpoint" "interface_endpoints" {
  for_each            = local.aws_services
  vpc_id              = aws_vpc.eks_vpc.id
  service_name        = each.value
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  security_group_ids  = [aws_security_group.vpc_endpoints_sg.id]

  subnet_ids = [
    aws_subnet.private_subnet_1.id,
    aws_subnet.private_subnet_2.id
  ]
}