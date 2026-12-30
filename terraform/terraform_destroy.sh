#!/usr/bin/bash

# #!/bin/bash

ENVIRONMENT=${1:-development}

TFVARS="${ENVIRONMENT}.tfvars"

if [ ! -f "$TFVARS" ]; then
    echo "Environment file not found: $TFVARS"
    exit 1
fi

echo "Destroying infrastructure for $ENVIRONMENT"


# terraform -chdir=kubernetes-in-terraform destroy \
#     -var-file="../$TFVARS" \
#     -compact-warnings      \
#     -auto-approve


# terraform -chdir=karpenter destroy \
#     -var-file="../$TFVARS" \
#     -compact-warnings      \
#     -auto-approve


# terraform -chdir=eks-cluster destroy \
#     -var-file="../$TFVARS" \
#     -compact-warnings      \
#     -auto-approve