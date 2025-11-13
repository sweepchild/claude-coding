#!/bin/bash

# Cluster API Management Cluster Setup Script
# This script sets up a Kind cluster as a management cluster for Cluster API

set -e

echo "🚀 Setting up Cluster API Management Cluster..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check prerequisites
echo -e "${YELLOW}Checking prerequisites...${NC}"

command -v kind >/dev/null 2>&1 || {
    echo -e "${RED}❌ kind is required but not installed. Install from https://kind.sigs.k8s.io/${NC}"
    exit 1
}

command -v kubectl >/dev/null 2>&1 || {
    echo -e "${RED}❌ kubectl is required but not installed.${NC}"
    exit 1
}

command -v docker >/dev/null 2>&1 || {
    echo -e "${RED}❌ docker is required but not installed.${NC}"
    exit 1
}

echo -e "${GREEN}✅ All prerequisites met!${NC}"

# Configuration
MANAGEMENT_CLUSTER_NAME="${MANAGEMENT_CLUSTER_NAME:-capi-management}"
KUBERNETES_VERSION="${KUBERNETES_VERSION:-v1.28.0}"

echo -e "${YELLOW}Creating Kind management cluster: ${MANAGEMENT_CLUSTER_NAME}${NC}"

# Create Kind cluster
cat <<EOF | kind create cluster --name ${MANAGEMENT_CLUSTER_NAME} --config=-
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
  extraMounts:
  - hostPath: /var/run/docker.sock
    containerPath: /var/run/docker.sock
EOF

echo -e "${GREEN}✅ Management cluster created${NC}"

# Set kubectl context
kubectl cluster-info --context kind-${MANAGEMENT_CLUSTER_NAME}

# Install clusterctl if not present
echo -e "${YELLOW}Checking for clusterctl...${NC}"
if ! command -v clusterctl >/dev/null 2>&1; then
    echo -e "${YELLOW}Installing clusterctl...${NC}"

    # Detect OS and architecture
    OS=$(uname -s | tr '[:upper:]' '[:lower:]')
    ARCH=$(uname -m)

    if [ "$ARCH" = "x86_64" ]; then
        ARCH="amd64"
    elif [ "$ARCH" = "aarch64" ]; then
        ARCH="arm64"
    fi

    CLUSTERCTL_VERSION="v1.6.0"

    curl -L "https://github.com/kubernetes-sigs/cluster-api/releases/download/${CLUSTERCTL_VERSION}/clusterctl-${OS}-${ARCH}" -o /tmp/clusterctl
    chmod +x /tmp/clusterctl
    sudo mv /tmp/clusterctl /usr/local/bin/clusterctl

    echo -e "${GREEN}✅ clusterctl installed${NC}"
else
    echo -e "${GREEN}✅ clusterctl already installed${NC}"
fi

# Initialize Cluster API with Docker provider
echo -e "${YELLOW}Initializing Cluster API with Docker provider...${NC}"

clusterctl init --infrastructure docker

echo -e "${YELLOW}Waiting for Cluster API controllers to be ready...${NC}"

# Wait for CAPI controller
kubectl wait --for=condition=Available --timeout=300s \
    deployment/capi-controller-manager \
    -n capi-system

# Wait for CAPI kubeadm bootstrap controller
kubectl wait --for=condition=Available --timeout=300s \
    deployment/capi-kubeadm-bootstrap-controller-manager \
    -n capi-kubeadm-bootstrap-system

# Wait for CAPI kubeadm control plane controller
kubectl wait --for=condition=Available --timeout=300s \
    deployment/capi-kubeadm-control-plane-controller-manager \
    -n capi-kubeadm-control-plane-system

# Wait for Docker infrastructure provider controller
kubectl wait --for=condition=Available --timeout=300s \
    deployment/capd-controller-manager \
    -n capd-system

echo -e "${GREEN}✅ Cluster API controllers are ready!${NC}"

# Display cluster info
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Management Cluster Setup Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Management cluster: ${MANAGEMENT_CLUSTER_NAME}"
echo "Kubectl context: kind-${MANAGEMENT_CLUSTER_NAME}"
echo ""
echo "Next steps:"
echo "1. Verify the installation:"
echo "   kubectl get deployments -A"
echo ""
echo "2. Create a workload cluster:"
echo "   cd ../workload"
echo "   ./deploy-workload-cluster.sh"
echo ""
echo "3. Check cluster status:"
echo "   kubectl get clusters -A"
echo ""
echo -e "${GREEN}Happy clustering! 🎉${NC}"
