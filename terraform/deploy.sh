#!/usr/bin/bash

# #!/bin/bash

set -eou

ENVIRONMENT=${1:-development}

TFVARS="${ENVIRONMENT}.tfvars"

if [ ! -f "$TFVARS" ]; then
    echo "Environment file not found: $TFVARS"
    exit 1
fi

echo "Deploying infrastructure for $ENVIRONMENT"

terraform -chdir=eks-cluster init

# terraform apply \
#     -var-file="$TFVARS" \
    # -auto-approve


terraform -chdir=karpenter init

# terraform apply \
#     -var-file="$TFVARS" \
#     -auto-approve

terraform -chdir=kubernetes-in-terraform init

# echo "Deployment completed!"