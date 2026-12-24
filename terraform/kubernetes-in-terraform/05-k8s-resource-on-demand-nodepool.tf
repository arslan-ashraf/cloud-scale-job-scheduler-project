resource "kubernetes_manifest" "on_demand_nodepool" {
  count = var.deployment_phase == "k8s-resource" ? 1 : 0

  depends_on = [
    kubernetes_manifest.main_ec2_nodeclass
  ]

  manifest = {
    apiVersion = "karpenter.sh/v1"
    kind       = "NodePool"

    metadata = {
      name = "on-demand-nodepool"
    }

    spec = {
      template = {
        spec = {
          nodeClassRef = {
            group = "karpenter.k8s.aws"
            kind  = "EC2NodeClass"
            name  = "main-ec2-nodeclass"
          }

          taints        = []
          startupTaints = []

          requirements = [
            {
              key      = "kubernetes.io/arch"
              operator = "In"
              values   = ["amd64"]
            },
            {
              key      = "kubernetes.io/os"
              operator = "In"
              values   = ["linux"]
            },
            {
              key      = "karpenter.sh/capacity-type"
              operator = "In"
              values   = ["on-demand"]
            },
            {
              key      = "karpenter.k8s.aws/instance-family"
              operator = "In"
              values   = var.on_demand_nodepool_instance_families
            },
            {
              key      = "karpenter.k8s.aws/instance-size"
              operator = "In"
              values   = var.on_demand_nodepool_instance_sizes
            },
            {
              key      = "topology.kubernetes.io/zone"
              operator = "In"
              values   = var.nodepool_availability_zones
            }
          ]
        }
      }

      # cluster wide maximum number of vCPUs that can be provisioned
      # by Karpenter
      limits = {
        cpu = var.cluster_wide_num_vCPUS_max_limit
      }

      disruption = {
        consolidationPolicy = var.karpenter_consolidation_policy
        # how long to wait before terminating instances
        consolidateAfter = var.karpenter_consolidate_after_in_seconds
      }
    }
  }
}