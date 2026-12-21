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

terraform apply \
    -var-file="$TFVARS" \
    -var="deployment_phase=eks" \
#     -auto-approve

# echo "Deploying Kubernetes resources for $ENVIRONMENT"

# terraform apply \
#     -var-file="$TFVARS" \
#     -var="deployment_phase=k8s-resource" \
#     -auto-approve

# echo "Deployment completed!"