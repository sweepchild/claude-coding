#!/bin/bash

# Cluster API Quick Start Script
# This script provides an interactive quick start experience

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

clear

echo -e "${CYAN}"
cat << "EOF"
╔═══════════════════════════════════════════════════════════════╗
║                                                               ║
║     🚀 Kubernetes Cluster API Quick Start 🚀                 ║
║                                                               ║
║     Kubernetes cluster'larını Kubernetes kaynakları           ║
║     olarak yönetin!                                          ║
║                                                               ║
╚═══════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

echo -e "${YELLOW}Bu script size Cluster API'yi hızlıca başlatmanız için yardımcı olacak.${NC}"
echo ""

# Menu
PS3=$'\n\033[0;36mSeçiminizi yapın (1-5):\033[0m '
options=(
    "🏗️  Management Cluster Kur"
    "🌐 Workload Cluster Deploy Et"
    "📊 Cluster Durumunu Görüntüle"
    "🧹 Her Şeyi Temizle"
    "❌ Çıkış"
)

select opt in "${options[@]}"
do
    case $opt in
        "🏗️  Management Cluster Kur")
            echo ""
            echo -e "${GREEN}Management cluster kuruluyor...${NC}"
            echo ""
            cd management
            ./setup-management-cluster.sh
            cd ..
            echo ""
            echo -e "${YELLOW}Devam etmek için Enter'a basın...${NC}"
            read
            exec "$0"
            ;;
        "🌐 Workload Cluster Deploy Et")
            echo ""
            echo -e "${GREEN}Workload cluster deploy ediliyor...${NC}"
            echo ""
            cd workload
            ./deploy-workload-cluster.sh
            cd ..
            echo ""
            echo -e "${YELLOW}Devam etmek için Enter'a basın...${NC}"
            read
            exec "$0"
            ;;
        "📊 Cluster Durumunu Görüntüle")
            echo ""
            ./status.sh
            echo ""
            echo -e "${YELLOW}Devam etmek için Enter'a basın...${NC}"
            read
            exec "$0"
            ;;
        "🧹 Her Şeyi Temizle")
            echo ""
            echo -e "${RED}⚠️  UYARI: Bu işlem tüm cluster'ları silecektir!${NC}"
            echo ""
            ./cleanup.sh
            echo ""
            echo -e "${YELLOW}Devam etmek için Enter'a basın...${NC}"
            read
            exec "$0"
            ;;
        "❌ Çıkış")
            echo ""
            echo -e "${GREEN}Görüşmek üzere! 👋${NC}"
            echo ""
            break
            ;;
        *)
            echo -e "${RED}Geçersiz seçim: $REPLY${NC}"
            ;;
    esac
done
