#!/bin/bash

# Cluster API Workload Cluster Deployment Script
# This script deploys a workload cluster using Cluster API

set -e

echo "🚀 Deploying Cluster API Workload Cluster..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check prerequisites
echo -e "${YELLOW}Checking prerequisites...${NC}"

command -v kubectl >/dev/null 2>&1 || {
    echo -e "${RED}❌ kubectl is required but not installed.${NC}"
    exit 1
}

command -v clusterctl >/dev/null 2>&1 || {
    echo -e "${RED}❌ clusterctl is required but not installed.${NC}"
    exit 1
}

echo -e "${GREEN}✅ All prerequisites met!${NC}"

# Configuration
CLUSTER_NAME="${CLUSTER_NAME:-capi-workload-cluster}"
WORKLOAD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check if management cluster is accessible
if ! kubectl get nodes &>/dev/null; then
    echo -e "${RED}❌ Cannot connect to management cluster. Please ensure your management cluster is running.${NC}"
    echo -e "${YELLOW}Run: cd ../management && ./setup-management-cluster.sh${NC}"
    exit 1
fi

# Check if CAPI is installed
if ! kubectl get deployments -n capi-system capi-controller-manager &>/dev/null; then
    echo -e "${RED}❌ Cluster API is not installed in the management cluster.${NC}"
    echo -e "${YELLOW}Run: cd ../management && ./setup-management-cluster.sh${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Management cluster is ready${NC}"

# Deploy workload cluster
echo -e "${YELLOW}Deploying workload cluster: ${CLUSTER_NAME}${NC}"

echo -e "${BLUE}📋 Applying cluster resources...${NC}"

# Apply cluster manifests
kubectl apply -f "${WORKLOAD_DIR}/cluster.yaml"
echo -e "${GREEN}✅ Cluster resource created${NC}"

kubectl apply -f "${WORKLOAD_DIR}/control-plane.yaml"
echo -e "${GREEN}✅ Control plane configuration created${NC}"

kubectl apply -f "${WORKLOAD_DIR}/machine-deployment.yaml"
echo -e "${GREEN}✅ Worker node deployment created${NC}"

echo ""
echo -e "${YELLOW}⏳ Waiting for cluster to be provisioned...${NC}"
echo -e "${BLUE}This may take 5-10 minutes...${NC}"
echo ""

# Wait for cluster to be ready
echo -e "${BLUE}Waiting for control plane to be initialized...${NC}"
kubectl wait --for=condition=ControlPlaneInitialized \
    cluster/${CLUSTER_NAME} \
    --timeout=10m

echo -e "${GREEN}✅ Control plane initialized!${NC}"

# Get kubeconfig for workload cluster
echo -e "${YELLOW}Getting kubeconfig for workload cluster...${NC}"
clusterctl get kubeconfig ${CLUSTER_NAME} > ${CLUSTER_NAME}.kubeconfig

if [ ! -f "${CLUSTER_NAME}.kubeconfig" ]; then
    echo -e "${RED}❌ Failed to get kubeconfig${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Kubeconfig saved to: ${CLUSTER_NAME}.kubeconfig${NC}"

# Install CNI (Calico)
echo -e "${YELLOW}Installing Calico CNI...${NC}"
kubectl --kubeconfig=${CLUSTER_NAME}.kubeconfig \
    apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.26.1/manifests/calico.yaml

echo -e "${GREEN}✅ Calico CNI installed${NC}"

# Wait for nodes to be ready
echo -e "${YELLOW}Waiting for nodes to be ready...${NC}"
kubectl --kubeconfig=${CLUSTER_NAME}.kubeconfig wait --for=condition=Ready nodes --all --timeout=10m

# Display cluster info
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Workload Cluster Deployed Successfully!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Cluster name: ${CLUSTER_NAME}"
echo "Kubeconfig: ${WORKLOAD_DIR}/${CLUSTER_NAME}.kubeconfig"
echo ""
echo "Cluster nodes:"
kubectl --kubeconfig=${CLUSTER_NAME}.kubeconfig get nodes
echo ""
echo "Cluster pods:"
kubectl --kubeconfig=${CLUSTER_NAME}.kubeconfig get pods -A
echo ""
echo "Next steps:"
echo ""
echo "1. Use the workload cluster:"
echo "   export KUBECONFIG=${WORKLOAD_DIR}/${CLUSTER_NAME}.kubeconfig"
echo "   kubectl get nodes"
echo ""
echo "2. Deploy your application:"
echo "   kubectl apply -f ../../k8s/"
echo ""
echo "3. Scale the cluster:"
echo "   kubectl scale machinedeployment ${CLUSTER_NAME}-md-0 --replicas=5"
echo ""
echo "4. Check cluster status from management cluster:"
echo "   kubectl get clusters,machines,kubeadmcontrolplanes"
echo ""
echo "5. Delete the workload cluster when done:"
echo "   kubectl delete cluster ${CLUSTER_NAME}"
echo ""
echo -e "${GREEN}Happy Kubernetes cluster management! 🎉${NC}"
