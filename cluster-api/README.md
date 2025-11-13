# Kubernetes Cluster API Project

Bu proje, Kubernetes Cluster API (CAPI) kullanarak Kubernetes cluster'larını deklaratif bir şekilde yönetmenizi sağlar. Cluster API, Kubernetes cluster'larını Kubernetes kaynakları olarak yönetmenin standart yoludur.

## 🎯 Özellikler

- **Deklaratif Cluster Yönetimi**: YAML dosyaları ile cluster tanımlama
- **Otomatik Provisioning**: Control plane ve worker node'ların otomatik oluşturulması
- **Ölçeklenebilirlik**: Kolayca scale up/down yapabilme
- **Multi-Cluster Yönetimi**: Tek bir management cluster'dan birden fazla workload cluster yönetimi
- **Infrastructure as Code**: GitOps friendly yapılandırma
- **Docker Provider**: Yerel geliştirme ve test için Docker tabanlı infrastructure

## 📋 Gereksinimler

### Zorunlu Araçlar

- **Docker** (20.10+): Container runtime
- **kubectl** (1.28+): Kubernetes CLI
- **kind** (0.20+): Kubernetes in Docker (management cluster için)
- **clusterctl** (1.6+): Cluster API CLI (setup script otomatik yükler)

### İsteğe Bağlı

- **helm** (3.0+): Uygulama deployment için
- **k9s**: Cluster monitoring için

### Kurulum

#### Docker
```bash
# Ubuntu/Debian
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
```

#### kubectl
```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
```

#### kind
```bash
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind
```

## 🚀 Hızlı Başlangıç

### 1. Management Cluster Oluşturma

Management cluster, Cluster API controller'larını barındıran ve workload cluster'ları yöneten cluster'dır.

```bash
cd cluster-api/management
./setup-management-cluster.sh
```

Bu script:
- Kind ile bir management cluster oluşturur
- Cluster API controller'larını yükler
- Docker infrastructure provider'ı kurar
- Gerekli tüm component'lerin hazır olmasını bekler

**Beklenen Süre:** 5-7 dakika

### 2. Workload Cluster Deploy Etme

Workload cluster, uygulamalarınızın çalışacağı asıl Kubernetes cluster'dır.

```bash
cd cluster-api/workload
./deploy-workload-cluster.sh
```

Bu script:
- 3 control plane node'lu bir cluster oluşturur
- 3 worker node deploy eder
- Calico CNI yükler
- Cluster'ın hazır olmasını bekler
- Kubeconfig dosyasını indirir

**Beklenen Süre:** 10-15 dakika

### 3. Workload Cluster'a Erişim

```bash
# Kubeconfig'i kullan
export KUBECONFIG=./capi-workload-cluster.kubeconfig

# Node'ları kontrol et
kubectl get nodes

# Pod'ları listele
kubectl get pods -A
```

### 4. Uygulama Deploy Etme

```bash
# Örnek Node.js uygulamasını deploy et
kubectl apply -f ../../k8s/

# Deployment'ı kontrol et
kubectl get deployments
kubectl get pods
kubectl get services
```

## 📊 Cluster Durumunu İzleme

Cluster API kaynaklarının durumunu kontrol etmek için status script'ini kullanabilirsiniz:

```bash
cd cluster-api
./status.sh
```

Bu script şunları gösterir:
- Management cluster bilgisi
- Cluster API controller'ların durumu
- Tüm cluster'lar ve phase'leri
- Machine'ler ve durumları
- Control plane durumları
- Machine deployment durumları

### Manuel Kontroller

```bash
# Cluster'ları listele
kubectl get clusters

# Tüm CAPI kaynaklarını görüntüle
kubectl get clusters,machines,kubeadmcontrolplanes,machinedeployments

# Belirli bir cluster'ın detayları
kubectl describe cluster capi-workload-cluster

# Machine'leri kontrol et
kubectl get machines

# Control plane durumu
kubectl get kubeadmcontrolplanes
```

## 🔧 Cluster Yönetimi

### Cluster Ölçeklendirme

#### Worker Node'ları Ölçeklendirme

```bash
# Worker node sayısını artır
kubectl scale machinedeployment capi-workload-cluster-md-0 --replicas=5

# Durumu kontrol et
kubectl get machines
kubectl get machinedeployments
```

#### Control Plane Ölçeklendirme

```bash
# Control plane manifest'ini düzenle
kubectl edit kubeadmcontrolplane capi-workload-cluster-control-plane

# spec.replicas değerini değiştir (örn: 5)
# Kaydedip çık
```

### Cluster Güncelleme

#### Kubernetes Versiyonunu Güncelleme

```bash
# Control plane'i güncelle
kubectl patch kubeadmcontrolplane capi-workload-cluster-control-plane \
  --type merge \
  --patch '{"spec":{"version":"v1.29.0"}}'

# Worker node'ları güncelle
kubectl patch machinedeployment capi-workload-cluster-md-0 \
  --type merge \
  --patch '{"spec":{"template":{"spec":{"version":"v1.29.0"}}}}'
```

### Cluster Kubeconfig Alma

```bash
# Kubeconfig'i al
clusterctl get kubeconfig capi-workload-cluster > my-cluster.kubeconfig

# Kullan
kubectl --kubeconfig=my-cluster.kubeconfig get nodes
```

## 📁 Proje Yapısı

```
cluster-api/
├── README.md                          # Bu dosya
├── cleanup.sh                         # Temizleme scripti
├── status.sh                          # Durum kontrol scripti
│
├── management/                        # Management cluster dosyaları
│   └── setup-management-cluster.sh    # Management cluster kurulum scripti
│
├── workload/                          # Workload cluster manifests
│   ├── cluster.yaml                   # Cluster tanımı
│   ├── control-plane.yaml             # Control plane yapılandırması
│   ├── machine-deployment.yaml        # Worker node deployment
│   ├── calico.yaml                    # CNI talimatları
│   └── deploy-workload-cluster.sh     # Deployment scripti
│
└── providers/                         # Provider yapılandırmaları
    └── clusterctl.yaml                # clusterctl config örneği
```

## 🔍 Detaylı Kaynak Açıklamaları

### Cluster (cluster.yaml)

`Cluster` kaynağı, bir Kubernetes cluster'ının üst düzey tanımıdır:

```yaml
apiVersion: cluster.x-k8s.io/v1beta1
kind: Cluster
metadata:
  name: capi-workload-cluster
spec:
  clusterNetwork:
    pods:
      cidrBlocks: ["192.168.0.0/16"]    # Pod network CIDR
    services:
      cidrBlocks: ["10.128.0.0/12"]     # Service network CIDR
  controlPlaneRef:                       # Control plane referansı
    kind: KubeadmControlPlane
    name: capi-workload-cluster-control-plane
  infrastructureRef:                     # Infrastructure provider referansı
    kind: DockerCluster
    name: capi-workload-cluster
```

### KubeadmControlPlane (control-plane.yaml)

Control plane node'larının yapılandırması:

```yaml
apiVersion: controlplane.cluster.x-k8s.io/v1beta1
kind: KubeadmControlPlane
spec:
  replicas: 3                            # Control plane node sayısı
  version: v1.28.0                       # Kubernetes versiyonu
  machineTemplate:                       # Node şablonu
    infrastructureRef:
      kind: DockerMachineTemplate
  kubeadmConfigSpec:                     # Kubeadm yapılandırması
    clusterConfiguration: {...}
```

### MachineDeployment (machine-deployment.yaml)

Worker node'ların deployment'ı:

```yaml
apiVersion: cluster.x-k8s.io/v1beta1
kind: MachineDeployment
spec:
  clusterName: capi-workload-cluster
  replicas: 3                            # Worker node sayısı
  template:
    spec:
      version: v1.28.0
      bootstrap:                         # Bootstrap config
        configRef:
          kind: KubeadmConfigTemplate
      infrastructureRef:                 # Infrastructure template
        kind: DockerMachineTemplate
```

## 🎓 İleri Seviye Konular

### GitOps Entegrasyonu

Cluster API manifest'leri GitOps araçlarıyla (Flux, ArgoCD) kullanılabilir:

```bash
# FluxCD örneği
flux create source git cluster-api-repo \
  --url=https://github.com/yourusername/cluster-api \
  --branch=main

flux create kustomization cluster-api \
  --source=cluster-api-repo \
  --path="./cluster-api/workload" \
  --prune=true
```

### Multi-Provider Desteği

Farklı infrastructure provider'lar kullanılabilir:

- **AWS (CAPA)**: AWS EC2 instance'ları
- **Azure (CAPZ)**: Azure Virtual Machines
- **GCP (CAPG)**: Google Compute Engine
- **vSphere (CAPV)**: VMware vSphere
- **Docker (CAPD)**: Local development (bu projede kullanılan)

### Cluster Templating

`clusterctl` ile template'ler oluşturabilirsiniz:

```bash
# Template oluştur
clusterctl generate cluster my-cluster \
  --kubernetes-version v1.28.0 \
  --control-plane-machine-count=3 \
  --worker-machine-count=3 \
  > my-cluster.yaml

# Deploy et
kubectl apply -f my-cluster.yaml
```

### Makine Health Checking

Machine'lerin otomatik health check'i:

```yaml
apiVersion: cluster.x-k8s.io/v1beta1
kind: MachineHealthCheck
metadata:
  name: capi-workload-cluster-mhc
spec:
  clusterName: capi-workload-cluster
  maxUnhealthy: 40%
  nodeStartupTimeout: 10m
  selector:
    matchLabels:
      cluster.x-k8s.io/deployment-name: capi-workload-cluster-md-0
  unhealthyConditions:
  - type: Ready
    status: Unknown
    timeout: 5m
  - type: Ready
    status: "False"
    timeout: 5m
```

## 🛠️ Sorun Giderme

### Cluster Oluşturulmuyor

```bash
# Cluster event'lerini kontrol et
kubectl describe cluster capi-workload-cluster

# Machine'lerin durumunu kontrol et
kubectl get machines
kubectl describe machine <machine-name>

# Controller loglarını kontrol et
kubectl logs -n capi-system deployment/capi-controller-manager
```

### Node'lar Ready Olmaz

```bash
# Workload cluster'daki node'ları kontrol et
kubectl --kubeconfig=capi-workload-cluster.kubeconfig get nodes

# CNI kurulumunu kontrol et
kubectl --kubeconfig=capi-workload-cluster.kubeconfig get pods -n kube-system

# Node detaylarını incele
kubectl --kubeconfig=capi-workload-cluster.kubeconfig describe node <node-name>
```

### Docker Container'lar Başlamıyor

```bash
# Docker container'ları listele
docker ps -a | grep capi

# Container loglarını kontrol et
docker logs <container-id>

# Docker resource'ları kontrol et
docker system df
docker system prune  # Gerekliyse temizlik
```

### Management Cluster Sorunları

```bash
# Kind cluster'ı kontrol et
kind get clusters

# Kind cluster loglarını al
kind export logs --name capi-management

# Context'i kontrol et
kubectl config current-context
```

## 🧹 Temizleme

### Workload Cluster'ı Silme

```bash
# Cluster'ı sil (machine'ler otomatik silinir)
kubectl delete cluster capi-workload-cluster

# Silme işlemini izle
kubectl get clusters
kubectl get machines
```

### Her Şeyi Temizleme

```bash
cd cluster-api
./cleanup.sh
```

Bu script:
- Workload cluster'ı siler
- Management cluster'ı siler
- Kubeconfig dosyalarını temizler

### Manuel Temizleme

```bash
# Workload cluster'ı sil
kubectl delete cluster capi-workload-cluster

# Management cluster'ı sil
kind delete cluster --name capi-management

# Kubeconfig dosyalarını sil
rm -f cluster-api/workload/*.kubeconfig
```

## 📚 Kaynaklar

### Resmi Dokümantasyon

- [Cluster API Documentation](https://cluster-api.sigs.k8s.io/)
- [Cluster API Book](https://cluster-api.sigs.k8s.io/introduction.html)
- [Docker Provider (CAPD)](https://github.com/kubernetes-sigs/cluster-api/tree/main/test/infrastructure/docker)
- [clusterctl Reference](https://cluster-api.sigs.k8s.io/clusterctl/overview.html)

### Topluluk ve Destek

- [Kubernetes Slack #cluster-api](https://kubernetes.slack.com/messages/cluster-api)
- [GitHub Repository](https://github.com/kubernetes-sigs/cluster-api)
- [Office Hours](https://docs.google.com/document/d/1Ys3W8k9m-PzEOxLFnlPZXqwrN8bJHHH_rcvL1-8-Kl8)

### Öğrenme Kaynakları

- [CNCF Cluster API Tutorial](https://www.youtube.com/watch?v=9H8flXm_lKk)
- [Cluster API Deep Dive](https://cluster-api.sigs.k8s.io/user/concepts.html)
- [Provider Implementations](https://cluster-api.sigs.k8s.io/reference/providers.html)

## 🤝 Katkıda Bulunma

Bu proje, Cluster API'yi öğrenmek ve denemek için tasarlanmıştır. Geliştirmeler için:

1. Projeyi fork edin
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Değişikliklerinizi commit edin (`git commit -m 'feat: Add amazing feature'`)
4. Branch'i push edin (`git push origin feature/amazing-feature`)
5. Pull Request açın

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır.

## ✨ Özellikler ve Yol Haritası

### Mevcut Özellikler

- ✅ Docker provider ile local cluster management
- ✅ Multi-control-plane high availability
- ✅ Automated cluster provisioning
- ✅ Worker node scaling
- ✅ CNI installation (Calico)
- ✅ Health checking scripts
- ✅ Comprehensive documentation

### Planlanan Özellikler

- 🔄 Cloud provider örnekleri (AWS, Azure, GCP)
- 🔄 GitOps workflow examples
- 🔄 Machine health check otomasyonu
- 🔄 Cluster upgrade stratejileri
- 🔄 Backup ve disaster recovery
- 🔄 Monitoring ve observability entegrasyonu

## 🙋 Sık Sorulan Sorular (SSS)

### Cluster API nedir?

Cluster API, Kubernetes cluster'larını Kubernetes kaynakları olarak yönetmenizi sağlayan bir Kubernetes projesidir. Infrastructure as Code prensibiyle çalışır.

### Production'da kullanılabilir mi?

Evet! Cluster API v1.0+ production-ready kabul edilir. Ancak bu Docker provider örneği sadece development ve test içindir. Production için AWS, Azure, GCP gibi provider'lar kullanılmalıdır.

### Maliyet ne kadar?

Docker provider tamamen ücretsizdir ve local makinenizde çalışır. Cloud provider'lar için maliyetler kullandığınız cloud service'e bağlıdır.

### Hangi Kubernetes versiyonları desteklenir?

Cluster API, genellikle son 3 minor Kubernetes versiyonunu destekler. Bu proje v1.28.0 kullanıyor ancak v1.26.x - v1.29.x arası herhangi bir versiyon kullanılabilir.

### Birden fazla workload cluster oluşturabilir miyim?

Evet! Tek bir management cluster'dan istediğiniz kadar workload cluster yönetebilirsiniz. Her cluster için farklı bir isim kullanın.

---

**İyi cluster yönetimleri! 🚀**

> Bu proje Cluster API'nin gücünü ve esnekliğini göstermek için oluşturulmuştur. Sorularınız için issue açabilir veya PR gönderebilirsiniz.
