# Quick Start Guide - Kubernetes Gateway API

This guide will help you quickly deploy the application using Kubernetes Gateway API.

## Prerequisites

- Kubernetes cluster (minikube, kind, or cloud provider)
- kubectl installed and configured
- Docker installed (for building images)

## Quick Deployment (5 minutes)

### Step 1: Install Gateway API CRDs

```bash
kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.0.0/standard-install.yaml
```

### Step 2: Install Istio (Gateway Controller)

```bash
# Download Istio
curl -L https://istio.io/downloadIstio | sh -
cd istio-*

# Install Istio
./bin/istioctl install --set profile=minimal -y

# Go back to project directory
cd ..
```

### Step 3: Build and Load Docker Image

**For Minikube:**
```bash
eval $(minikube docker-env)
docker build -t hello-kubernetes-app:latest .
```

**For Kind:**
```bash
docker build -t hello-kubernetes-app:latest .
kind load docker-image hello-kubernetes-app:latest
```

### Step 4: Deploy Everything

```bash
# Deploy all Kubernetes resources
kubectl apply -f k8s/

# Wait for deployment to be ready
kubectl wait --for=condition=available deployment/hello-kubernetes-app --timeout=2m

# Wait for Gateway to be ready
kubectl wait --for=condition=Programmed gateway/hello-kubernetes-gateway --timeout=2m
```

### Step 5: Test the Application

**Get the Gateway IP:**
```bash
kubectl get gateway hello-kubernetes-gateway
```

**Test with port-forward (easiest for local testing):**
```bash
# In one terminal, forward the Istio gateway port
kubectl port-forward -n istio-system svc/istio-ingressgateway 8080:80

# In another terminal, test the endpoints
curl -H "Host: hello-kubernetes.example.com" http://localhost:8080/
curl -H "Host: hello-kubernetes.example.com" http://localhost:8080/health
curl -H "Host: hello-kubernetes.example.com" http://localhost:8080/api/info
curl -H "Host: hello-kubernetes.example.com" http://localhost:8080/api/users
curl -H "Host: hello-kubernetes.example.com" http://localhost:8080/api/products
curl -H "Host: hello-kubernetes.example.com" http://localhost:8080/api/status
```

## Verify Deployment

```bash
# Check all resources
kubectl get all
kubectl get gateway
kubectl get httproute

# Check pod logs
kubectl logs -l app=hello-kubernetes-app --tail=50

# Describe Gateway for status details
kubectl describe gateway hello-kubernetes-gateway

# Describe HTTPRoute for routing details
kubectl describe httproute hello-kubernetes-route
```

## What Was Deployed?

1. **Deployment** (`k8s/deployment.yaml`): 3 replicas of the Node.js app with health probes
2. **Service** (`k8s/service.yaml`): ClusterIP service exposing port 80
3. **Gateway** (`k8s/gateway.yaml`): Network entry point for HTTP traffic on port 80
4. **HTTPRoute** (`k8s/httproute.yaml`): Routing rules directing traffic to the service

## Architecture

```
Internet → Gateway (port 80) → HTTPRoute → Service (port 80) → Pods (port 3000)
```

The Gateway API provides:
- **Gateway**: Infrastructure configuration (like LoadBalancer)
- **HTTPRoute**: Application routing rules (path-based, header-based, etc.)
- Clear separation of concerns between platform and application teams

## Troubleshooting

**Pods not starting?**
```bash
kubectl describe pod -l app=hello-kubernetes-app
kubectl logs -l app=hello-kubernetes-app
```

**Gateway not ready?**
```bash
kubectl describe gateway hello-kubernetes-gateway
kubectl get events --field-selector involvedObject.name=hello-kubernetes-gateway
```

**HTTPRoute issues?**
```bash
kubectl describe httproute hello-kubernetes-route
```

**Can't access the app?**
```bash
# Test from inside the cluster
kubectl run curl-test --image=curlimages/curl -it --rm -- \
  curl -H "Host: hello-kubernetes.example.com" http://hello-kubernetes-app.default.svc.cluster.local/
```

## Cleanup

```bash
# Delete all resources
kubectl delete -f k8s/

# Optionally, uninstall Istio
istioctl uninstall --purge -y

# Optionally, remove Gateway API CRDs
kubectl delete -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.0.0/standard-install.yaml
```

## Next Steps

- Explore the [full README](README.md) for advanced features
- Try traffic splitting between multiple versions
- Implement header-based routing
- Add TLS/HTTPS support
- Configure rate limiting and other policies
