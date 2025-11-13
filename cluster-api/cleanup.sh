#!/bin/bash

# Cluster API Cleanup Script
# This script cleans up all Cluster API resources

set -e

echo "🧹 Cleaning up Cluster API resources..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

CLUSTER_NAME="${CLUSTER_NAME:-capi-workload-cluster}"
MANAGEMENT_CLUSTER_NAME="${MANAGEMENT_CLUSTER_NAME:-capi-management}"

echo -e "${YELLOW}This will delete:${NC}"
echo "  - Workload cluster: ${CLUSTER_NAME}"
echo "  - Management cluster: ${MANAGEMENT_CLUSTER_NAME}"
echo ""
read -p "Are you sure? (yes/no): " -r
echo

if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

# Delete workload cluster
echo -e "${YELLOW}Deleting workload cluster: ${CLUSTER_NAME}${NC}"

if kubectl get cluster ${CLUSTER_NAME} &>/dev/null; then
    kubectl delete cluster ${CLUSTER_NAME}
    echo -e "${GREEN}✅ Workload cluster deleted${NC}"

    echo -e "${YELLOW}Waiting for cluster to be fully deleted...${NC}"
    kubectl wait --for=delete cluster/${CLUSTER_NAME} --timeout=10m || true
else
    echo -e "${BLUE}ℹ️  Workload cluster not found${NC}"
fi

# Delete management cluster
echo -e "${YELLOW}Deleting management cluster: ${MANAGEMENT_CLUSTER_NAME}${NC}"

if kind get clusters | grep -q "^${MANAGEMENT_CLUSTER_NAME}$"; then
    kind delete cluster --name ${MANAGEMENT_CLUSTER_NAME}
    echo -e "${GREEN}✅ Management cluster deleted${NC}"
else
    echo -e "${BLUE}ℹ️  Management cluster not found${NC}"
fi

# Cleanup kubeconfig file
if [ -f "workload/${CLUSTER_NAME}.kubeconfig" ]; then
    rm "workload/${CLUSTER_NAME}.kubeconfig"
    echo -e "${GREEN}✅ Kubeconfig file deleted${NC}"
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Cleanup Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "All Cluster API resources have been removed."
echo ""
