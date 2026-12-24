data "terraform_remote_state" "karpenter" {
  backend = "local"

  config = {
    path = "${path.module}/../karpenter/terraform.tfstate"
  }
}

locals {
  karpenter_outputs       = data.terraform_remote_state.karpenter.outputs
  karpenter_node_role_arn = local.karpenter_outputs.karpenter_node_role_arn
}