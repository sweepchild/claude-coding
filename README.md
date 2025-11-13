# Hello Kubernetes App

A simple Node.js Express application containerized with Docker and ready for Kubernetes deployment.

## Features

- Simple REST API with health checks
- Containerized with Docker
- Kubernetes-ready manifests
- Production-ready configuration with resource limits
- Health probes (liveness and readiness)
- Graceful shutdown handling

## API Endpoints

- `GET /` - Main endpoint returning app info
- `GET /health` - Health check endpoint
- `GET /api/info` - System information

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

## Kubernetes Cluster API

Bu proje ayrıca **Kubernetes Cluster API** implementasyonu içermektedir! Cluster API, Kubernetes cluster'larını deklaratif bir şekilde yönetmenizi sağlar.

### 🚀 Cluster API ile Neler Yapabilirsiniz?

- **Deklaratif Cluster Yönetimi**: YAML dosyaları ile cluster'ları tanımlayın
- **Otomatik Provisioning**: Control plane ve worker node'ları otomatik oluşturun
- **Kolay Ölçeklendirme**: Cluster'ınızı kolayca scale edin
- **Multi-Cluster Yönetimi**: Birden fazla cluster'ı tek noktadan yönetin
- **Infrastructure as Code**: GitOps friendly yapılandırma

### 📚 Başlangıç

Cluster API projesini kullanmaya başlamak için:

```bash
# Interaktif quick start
cd cluster-api
./quickstart.sh

# Veya manuel olarak

# 1. Management cluster kur
cd cluster-api/management
./setup-management-cluster.sh

# 2. Workload cluster deploy et
cd ../workload
./deploy-workload-cluster.sh

# 3. Durumu kontrol et
cd ..
./status.sh
```

### 📖 Detaylı Dokümantasyon

Cluster API projesi hakkında detaylı bilgi için: [cluster-api/README.md](./cluster-api/README.md)

Dokümantasyon içeriği:
- Hızlı başlangıç rehberi
- Cluster yönetimi ve ölçeklendirme
- İleri seviye konular (GitOps, multi-provider, etc.)
- Sorun giderme
- Türkçe açıklamalar

---

## Project Structure

```
.
├── Dockerfile              # Docker container configuration
├── .dockerignore          # Files to exclude from Docker build
├── package.json           # Node.js dependencies
├── server.js              # Application code
├── k8s/                   # Kubernetes manifests
│   ├── deployment.yaml    # Deployment configuration
│   └── service.yaml       # Service configuration
├── cluster-api/           # Cluster API project
│   ├── README.md          # Cluster API documentation (Turkish)
│   ├── quickstart.sh      # Interactive quick start
│   ├── status.sh          # Status monitoring script
│   ├── cleanup.sh         # Cleanup script
│   ├── management/        # Management cluster setup
│   ├── workload/          # Workload cluster manifests
│   └── providers/         # Provider configurations
└── README.md              # This file
```

## License

ISC
