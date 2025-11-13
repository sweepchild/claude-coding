# Hello Kubernetes App with Gateway API

A modern Node.js Express application containerized with Docker and ready for Kubernetes deployment using the Kubernetes Gateway API for advanced traffic management.

## Features

- Simple REST API with health checks
- Containerized with Docker
- Kubernetes-ready manifests
- **Kubernetes Gateway API integration** for modern traffic routing
- Production-ready configuration with resource limits
- Health probes (liveness and readiness)
- Graceful shutdown handling
- Path-based routing with HTTPRoute

## API Endpoints

- `GET /` - Main endpoint returning app info
- `GET /health` - Health check endpoint
- `GET /api/info` - System information
- `GET /api/users` - Sample users data
- `GET /api/products` - Sample products data
- `GET /api/status` - Service status information

## Local Development

### Prerequisites

- Node.js 18+
- npm

### Setup

```bash
# Install dependencies
npm install

# Run in development mode
npm run dev

# Run in production mode
npm start
```

The app will be available at `http://localhost:3000`

## Docker

### Build the Docker image

```bash
docker build -t hello-kubernetes-app:latest .
```

### Run the container locally

```bash
docker run -p 3000:3000 hello-kubernetes-app:latest
```

### Test the container

```bash
curl http://localhost:3000
curl http://localhost:3000/health
```

## Kubernetes Deployment

### Prerequisites

- Kubernetes cluster (minikube, kind, GKE, EKS, AKS, etc.)
- kubectl configured to connect to your cluster
- Docker (for building the image)

### Deployment Steps

#### 1. Build and load the Docker image

**For Minikube:**
```bash
# Set docker environment to use minikube's docker daemon
eval $(minikube docker-env)

# Build the image
docker build -t hello-kubernetes-app:latest .
```

**For Kind:**
```bash
# Build the image
docker build -t hello-kubernetes-app:latest .

# Load the image into kind cluster
kind load docker-image hello-kubernetes-app:latest
```

**For Cloud Providers (GKE, EKS, AKS):**
```bash
# Tag the image for your registry
docker tag hello-kubernetes-app:latest <your-registry>/hello-kubernetes-app:latest

# Push to registry
docker push <your-registry>/hello-kubernetes-app:latest

# Update k8s/deployment.yaml to use your registry image
```

#### 2. Deploy to Kubernetes

```bash
# Apply the deployment
kubectl apply -f k8s/deployment.yaml

# Apply the service
kubectl apply -f k8s/service.yaml

# Or apply all at once
kubectl apply -f k8s/
```

#### 3. Verify deployment

```bash
# Check pods
kubectl get pods

# Check deployment
kubectl get deployment hello-kubernetes-app

# Check service
kubectl get service hello-kubernetes-app

# View logs
kubectl logs -l app=hello-kubernetes-app
```

#### 4. Access the application

**For Minikube:**
```bash
minikube service hello-kubernetes-app
```

**For Kind:**
```bash
# Port forward to access locally
kubectl port-forward service/hello-kubernetes-app 8080:80
# Access at http://localhost:8080
```

**For Cloud Providers:**
```bash
# Get the external IP (may take a few minutes)
kubectl get service hello-kubernetes-app

# Once EXTERNAL-IP is available, access via:
curl http://<EXTERNAL-IP>
```

## Kubernetes Gateway API Deployment

The Kubernetes Gateway API is the successor to Ingress, providing a more expressive, extensible, and role-oriented API for managing ingress traffic.

### Prerequisites

- Kubernetes cluster (v1.26+)
- Gateway API CRDs installed
- A Gateway API implementation (Istio, Envoy Gateway, Kong, etc.)

### Install Gateway API CRDs

```bash
# Install the Gateway API CRDs
kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.0.0/standard-install.yaml

# Verify installation
kubectl get crd gateways.gateway.networking.k8s.io
kubectl get crd httproutes.gateway.networking.k8s.io
```

### Install a Gateway Controller

Choose one of these popular Gateway API implementations:

**Option 1: Istio (recommended for this example)**
```bash
# Download Istio
curl -L https://istio.io/downloadIstio | sh -
cd istio-*

# Install Istio with Gateway API support
./bin/istioctl install --set profile=minimal -y

# Verify Istio is running
kubectl get pods -n istio-system
```

**Option 2: Envoy Gateway**
```bash
# Install Envoy Gateway
kubectl apply -f https://github.com/envoyproxy/gateway/releases/download/latest/install.yaml

# Verify installation
kubectl get pods -n envoy-gateway-system
```

**Option 3: Kong Gateway**
```bash
# Install Kong using Helm
helm repo add kong https://charts.konghq.com
helm repo update
helm install kong kong/ingress -n kong --create-namespace

# Verify installation
kubectl get pods -n kong
```

### Deploy with Gateway API

#### 1. Deploy the application and service

```bash
# Apply the deployment and service
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml

# Verify pods are running
kubectl get pods -l app=hello-kubernetes-app
```

#### 2. Create the Gateway

```bash
# Apply the Gateway resource
kubectl apply -f k8s/gateway.yaml

# Check Gateway status
kubectl get gateway hello-kubernetes-gateway

# Wait for the Gateway to be ready
kubectl wait --for=condition=Programmed gateway/hello-kubernetes-gateway --timeout=5m
```

#### 3. Create the HTTPRoute

```bash
# Apply the HTTPRoute
kubectl apply -f k8s/httproute.yaml

# Verify the route
kubectl get httproute hello-kubernetes-route

# Check route status
kubectl describe httproute hello-kubernetes-route
```

#### 4. Get the Gateway IP/Hostname

```bash
# Get the Gateway address
kubectl get gateway hello-kubernetes-gateway -o jsonpath='{.status.addresses[0].value}'

# Or describe the Gateway
kubectl describe gateway hello-kubernetes-gateway
```

#### 5. Access the application

**Using the Gateway IP:**
```bash
# Get the Gateway external IP
GATEWAY_IP=$(kubectl get gateway hello-kubernetes-gateway -o jsonpath='{.status.addresses[0].value}')

# Test the endpoints
curl -H "Host: hello-kubernetes.example.com" http://$GATEWAY_IP/
curl -H "Host: hello-kubernetes.example.com" http://$GATEWAY_IP/health
curl -H "Host: hello-kubernetes.example.com" http://$GATEWAY_IP/api/info
curl -H "Host: hello-kubernetes.example.com" http://$GATEWAY_IP/api/users
curl -H "Host: hello-kubernetes.example.com" http://$GATEWAY_IP/api/products
curl -H "Host: hello-kubernetes.example.com" http://$GATEWAY_IP/api/status
```

**For local testing with port-forward:**
```bash
# Find the Gateway controller pod (for Istio)
kubectl port-forward -n istio-system svc/istio-ingressgateway 8080:80

# Test locally
curl -H "Host: hello-kubernetes.example.com" http://localhost:8080/
curl -H "Host: hello-kubernetes.example.com" http://localhost:8080/api/users
```

### Gateway API Resources Explained

**Gateway (`k8s/gateway.yaml`)**
- Defines the network entry point for your cluster
- Specifies which GatewayClass to use (e.g., `istio`)
- Configures listeners (HTTP on port 80)
- Controls which routes can attach to it

**HTTPRoute (`k8s/httproute.yaml`)**
- Defines HTTP routing rules
- Matches requests based on hostname and path
- Routes traffic to backend services
- Supports advanced features like:
  - Path-based routing
  - Header-based routing
  - Traffic splitting
  - Request/response modification

### Advanced Gateway API Features

#### Traffic Splitting (Blue/Green or Canary)

You can modify the HTTPRoute to split traffic between different versions:

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: hello-kubernetes-route
spec:
  parentRefs:
  - name: hello-kubernetes-gateway
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /api
    backendRefs:
    - name: hello-kubernetes-app-v1
      port: 80
      weight: 90
    - name: hello-kubernetes-app-v2
      port: 80
      weight: 10
```

#### Header-Based Routing

Route based on HTTP headers:

```yaml
rules:
- matches:
  - headers:
    - name: x-version
      value: v2
    path:
      type: PathPrefix
      value: /api
  backendRefs:
  - name: hello-kubernetes-app-v2
    port: 80
```

#### Request Redirection

Redirect HTTP to HTTPS:

```yaml
rules:
- matches:
  - path:
      type: PathPrefix
      value: /old-path
  filters:
  - type: RequestRedirect
    requestRedirect:
      path:
        type: ReplaceFullPath
        replaceFullPath: /new-path
      statusCode: 301
```

### Monitoring and Debugging

```bash
# Check Gateway status
kubectl describe gateway hello-kubernetes-gateway

# Check HTTPRoute status
kubectl describe httproute hello-kubernetes-route

# View Gateway events
kubectl get events --field-selector involvedObject.name=hello-kubernetes-gateway

# Check Gateway controller logs (for Istio)
kubectl logs -n istio-system -l app=istio-ingressgateway

# Test connectivity from within the cluster
kubectl run curl-test --image=curlimages/curl -it --rm -- sh
# Then inside the pod:
curl -H "Host: hello-kubernetes.example.com" http://hello-kubernetes-gateway-istio.default.svc.cluster.local/
```

### Cleanup Gateway Resources

```bash
# Delete in reverse order
kubectl delete httproute hello-kubernetes-route
kubectl delete gateway hello-kubernetes-gateway
kubectl delete -f k8s/
```

### Scaling

```bash
# Scale to 5 replicas
kubectl scale deployment hello-kubernetes-app --replicas=5

# Verify scaling
kubectl get pods
```

### Update deployment

```bash
# After making changes, rebuild the image
docker build -t hello-kubernetes-app:v2 .

# Update the deployment
kubectl set image deployment/hello-kubernetes-app hello-kubernetes-app=hello-kubernetes-app:v2

# Or update the YAML and reapply
kubectl apply -f k8s/deployment.yaml
```

### Delete deployment

```bash
# Delete all resources
kubectl delete -f k8s/

# Or delete individually
kubectl delete deployment hello-kubernetes-app
kubectl delete service hello-kubernetes-app
```

## Configuration

### Environment Variables

- `PORT` - Server port (default: 3000)
- `NODE_ENV` - Environment mode (development/production)

### Resource Limits

Current configuration in `k8s/deployment.yaml`:
- CPU Request: 100m
- CPU Limit: 200m
- Memory Request: 128Mi
- Memory Limit: 256Mi

Adjust these values based on your application needs.

## Monitoring

### Health Checks

- **Liveness Probe**: Checks if the app is running
- **Readiness Probe**: Checks if the app is ready to receive traffic

Both probes use the `/health` endpoint.

### View Logs

```bash
# View logs from all pods
kubectl logs -l app=hello-kubernetes-app

# Follow logs
kubectl logs -f -l app=hello-kubernetes-app

# View logs from specific pod
kubectl logs <pod-name>
```

## Troubleshooting

### Pods not starting

```bash
# Describe the pod to see events
kubectl describe pod <pod-name>

# Check pod logs
kubectl logs <pod-name>
```

### Image pull errors

- Ensure the image is built and available in the cluster
- For cloud deployments, verify registry credentials
- Check imagePullPolicy in deployment.yaml

### Service not accessible

```bash
# Check service endpoints
kubectl get endpoints hello-kubernetes-app

# Verify pods are running
kubectl get pods -l app=hello-kubernetes-app

# Check service details
kubectl describe service hello-kubernetes-app
```

## Project Structure

```
.
├── Dockerfile              # Docker container configuration
├── .dockerignore          # Files to exclude from Docker build
├── package.json           # Node.js dependencies
├── server.js              # Application code
├── k8s/                   # Kubernetes manifests
│   ├── deployment.yaml    # Deployment configuration
│   ├── service.yaml       # Service configuration (ClusterIP)
│   ├── gateway.yaml       # Gateway API Gateway resource
│   └── httproute.yaml     # Gateway API HTTPRoute resource
└── README.md              # This file
```

## License

ISC
