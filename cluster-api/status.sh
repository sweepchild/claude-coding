#!/bin/bash

# Cluster API Status Check Script
# This script displays the status of Cluster API resources

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${CYAN}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║        Cluster API Status Dashboard                   ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════════════════╝${NC}"
echo ""

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}❌ kubectl is not installed${NC}"
    exit 1
fi

# Check if connected to a cluster
if ! kubectl cluster-info &>/dev/null; then
    echo -e "${RED}❌ Cannot connect to Kubernetes cluster${NC}"
    echo -e "${YELLOW}Please ensure your management cluster is running and kubectl is configured${NC}"
    exit 1
fi

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}📊 Management Cluster Info${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
kubectl cluster-info | head -1
echo ""

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}🏗️  Cluster API Controllers${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

check_deployment() {
    local name=$1
    local namespace=$2

    if kubectl get deployment ${name} -n ${namespace} &>/dev/null; then
        local ready=$(kubectl get deployment ${name} -n ${namespace} -o jsonpath='{.status.readyReplicas}' 2>/dev/null || echo "0")
        local desired=$(kubectl get deployment ${name} -n ${namespace} -o jsonpath='{.status.replicas}' 2>/dev/null || echo "0")

        if [ "$ready" = "$desired" ] && [ "$ready" != "0" ]; then
            echo -e "${GREEN}✅${NC} ${name}: ${ready}/${desired} ready"
        else
            echo -e "${RED}❌${NC} ${name}: ${ready}/${desired} ready"
        fi
    else
        echo -e "${RED}❌${NC} ${name}: Not found"
    fi
}

check_deployment "capi-controller-manager" "capi-system"
check_deployment "capi-kubeadm-bootstrap-controller-manager" "capi-kubeadm-bootstrap-system"
check_deployment "capi-kubeadm-control-plane-controller-manager" "capi-kubeadm-control-plane-system"
check_deployment "capd-controller-manager" "capd-system"

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}🌐 Clusters${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

if kubectl get clusters &>/dev/null; then
    CLUSTERS=$(kubectl get clusters -o jsonpath='{.items[*].metadata.name}' 2>/dev/null)

    if [ -z "$CLUSTERS" ]; then
        echo -e "${YELLOW}ℹ️  No workload clusters found${NC}"
    else
        kubectl get clusters -o custom-columns=\
NAME:.metadata.name,\
PHASE:.status.phase,\
AGE:.metadata.creationTimestamp
    fi
else
    echo -e "${YELLOW}ℹ️  Cluster API not installed or no clusters found${NC}"
fi

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}🖥️  Machines${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

if kubectl get machines &>/dev/null; then
    MACHINES=$(kubectl get machines -o jsonpath='{.items[*].metadata.name}' 2>/dev/null)

    if [ -z "$MACHINES" ]; then
        echo -e "${YELLOW}ℹ️  No machines found${NC}"
    else
        kubectl get machines -o custom-columns=\
NAME:.metadata.name,\
CLUSTER:.spec.clusterName,\
PHASE:.status.phase,\
VERSION:.spec.version,\
AGE:.metadata.creationTimestamp
    fi
else
    echo -e "${YELLOW}ℹ️  No machines found${NC}"
fi

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}🎛️  Control Planes${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

if kubectl get kubeadmcontrolplanes &>/dev/null; then
    KCP=$(kubectl get kubeadmcontrolplanes -o jsonpath='{.items[*].metadata.name}' 2>/dev/null)

    if [ -z "$KCP" ]; then
        echo -e "${YELLOW}ℹ️  No control planes found${NC}"
    else
        kubectl get kubeadmcontrolplanes -o custom-columns=\
NAME:.metadata.name,\
CLUSTER:.metadata.labels.cluster\\.x-k8s\\.io/cluster-name,\
READY:.status.ready,\
REPLICAS:.status.replicas,\
VERSION:.spec.version,\
AGE:.metadata.creationTimestamp
    fi
else
    echo -e "${YELLOW}ℹ️  No control planes found${NC}"
fi

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}👷 Machine Deployments${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

if kubectl get machinedeployments &>/dev/null; then
    MD=$(kubectl get machinedeployments -o jsonpath='{.items[*].metadata.name}' 2>/dev/null)

    if [ -z "$MD" ]; then
        echo -e "${YELLOW}ℹ️  No machine deployments found${NC}"
    else
        kubectl get machinedeployments -o custom-columns=\
NAME:.metadata.name,\
CLUSTER:.spec.clusterName,\
REPLICAS:.status.replicas,\
READY:.status.readyReplicas,\
UPDATED:.status.updatedReplicas,\
AGE:.metadata.creationTimestamp
    fi
else
    echo -e "${YELLOW}ℹ️  No machine deployments found${NC}"
fi

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}📋 Quick Commands${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "Get cluster kubeconfig:"
echo "  clusterctl get kubeconfig <cluster-name> > cluster.kubeconfig"
echo ""
echo "Describe a cluster:"
echo "  kubectl describe cluster <cluster-name>"
echo ""
echo "Scale workers:"
echo "  kubectl scale machinedeployment <name> --replicas=<count>"
echo ""
echo "Delete a cluster:"
echo "  kubectl delete cluster <cluster-name>"
echo ""
echo -e "${CYAN}╚════════════════════════════════════════════════════════╝${NC}"
