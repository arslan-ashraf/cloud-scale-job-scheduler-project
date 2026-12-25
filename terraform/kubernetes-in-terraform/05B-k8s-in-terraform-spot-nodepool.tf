resource "kubernetes_manifest" "spot_nodepool" {
  depends_on = [
    kubernetes_manifest.main_ec2_nodeclass
  ]

  manifest = {
    apiVersion = "karpenter.sh/v1"
    kind       = "NodePool"

    metadata = {
      name = "spot-nodepool"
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
              values   = ["spot"]
            },
            {
              key      = "karpenter.k8s.aws/instance-family"
              operator = "In"
              values   = var.spot_nodepool_instance_families
            },
            {
              key      = "karpenter.k8s.aws/instance-size"
              operator = "In"
              values   = var.spot_nodepool_instance_sizes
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
        # scale down policy
        consolidationPolicy = var.karpenter_consolidation_policy
        # how long to wait before terminating instances
        consolidateAfter = var.karpenter_consolidate_after_in_seconds

        budgets = [
          {
            nodes   = "100%" # allow all nodes to be disrupted if needed
            reasons = ["Drifted", "Underutilized", "Empty"]
          }
        ]
      }
    }
  }
}