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
              values   = ["t3", "t3a", "t2", "c5", "c5a", "c6a", "c6i", "c7i", "c7g", "m7i"]
            },
            {
              key      = "karpenter.k8s.aws/instance-size"
              operator = "In"
              values   = ["micro", "small", "medium", "large"]
            },
            {
              key      = "topology.kubernetes.io/zone"
              operator = "In"
              values   = ["us-east-1a", "us-east-1b"]
            }
          ]
        }
      }

      # cluster wide max scaling limit in vCPUs
      limits = {
        cpu = var.cluster_wide_num_vCPUS_max_limit
      }

      disruption = {
        consolidationPolicy = "WhenEmptyOrUnderutilized"
        # how long to wait before terminating instances
        consolidateAfter = "30s"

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