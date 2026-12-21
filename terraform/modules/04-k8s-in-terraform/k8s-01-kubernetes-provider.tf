terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.73.0"
    }

    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.6.0"
    }

  }
}

provider "aws" {
  region = "us-east-1"
}

# data "aws_eks_cluster_auth" "cluster" {
#   name = var.eks_cluster_name
# }


# # connect Kubernetes Terraform API to EKS cluster
# # allows creation of Kubernetes resources using Terraform instead
# # of yaml files, this is only a best practice when Terraform results
# # need to be dynamically injected into a Kubernetes resource
# provider "kubernetes" {
#   host                   = var.eks_cluster_endpoint
#   cluster_ca_certificate = base64decode(var.eks_cluster_certificate_authority_data)
#   token                  = data.aws_eks_cluster_auth.cluster.token
# }


data "aws_eks_cluster" "main" {
  count = var.deployment_phase == "k8s-resource" ? 1 : 0
  name = var.eks_cluster_name
}

data "aws_eks_cluster_auth" "main" {
  count = var.deployment_phase == "k8s-resource" ? 1 : 0
  name = var.cluster_name
}

provider "kubernetes" {
  host = try(
    data.aws_eks_cluster.main[0].endpoint,
    "https://127.0.0.1"
  )

  cluster_ca_certificate = try(
    base64decode(
      data.aws_eks_cluster.main[0].certificate_authority[0].data
    ),
    null
  )

  token = try(
    data.aws_eks_cluster_auth.main[0].token,
    null
  )
}