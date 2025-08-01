# Axelar Node Deployment - InteropLabs Home Assessment

This repository contains a development-ready Kubernetes deployment solution for Axelar blockchain nodes, implemented as a comprehensive Helm chart. This project addresses the SRE/DevOps Engineer assignment requirements for deploying and understanding Axelar nodes in a Kubernetes environment.

## 📋 Assignment Overview

This implementation covers both required tasks:

### Task 1: Kubernetes Deployment ✅
- **Objective**: Create Kubernetes manifests for deploying Axelar nodes
- **Solution**: Development-focused Helm chart for local testnet deployment
- **Testing**: Designed for minikube compatibility
- **Monitoring**: Prometheus metrics endpoint integration

### Task 2: Validator Analysis ✅
- **Objective**: Research validator requirements and configuration
- **Analysis**: Comprehensive documentation and configuration comparison
- **Investigation**: Directory structure analysis and purpose documentation

## 🚀 Quick Start

### Prerequisites
- Kubernetes 1.20+ (minikube, OrbStack, or kind recommended for testing)
- Helm 3.2.0+
- At least 50Gi storage available
- Docker with platform support for linux/amd64

### Deploy the Axelar Node

```bash
# Clone the repository
git clone <repository-url>
cd interoplabs-home-assessment

# Pre-pull the Docker image for ARM64 compatibility (if needed)
docker pull --platform linux/amd64 axelarnet/axelar-core:v1.2.1

# Install the Helm chart
helm install axelar-node ./charts/axelar-node

# Monitor deployment
kubectl get pods
kubectl logs -f axelar-node-0

# Check node status
kubectl exec axelar-node-0 -- axelard status --home /axelar/.axelar_testnet
```

### Access Prometheus Metrics

```bash
# Forward the metrics port
kubectl port-forward axelar-node-0 26660:26660

# Access metrics endpoint
curl http://localhost:26660/metrics
```

## 📁 Repository Structure

```
interoplabs-home-assessment/
├── README.md                           # This file
└── charts/
    └── axelar-node/                    # Helm chart for Axelar node
        ├── Chart.yaml                  # Chart metadata
        ├── values.yaml                 # Default configuration values
        ├── README.md                   # Detailed chart documentation
        └── templates/                  # Kubernetes manifests
            ├── statefulset.yaml       # Main application deployment
            ├── service.yaml           # Service exposure
            ├── configmap.yaml         # Configuration management
            ├── rbac.yaml              # Role-based access control
            ├── networkpolicy.yaml     # Network security policies
            ├── servicemonitor.yaml    # Prometheus metrics collection
            ├── pdb.yaml               # Pod disruption budget
            ├── hpa.yaml               # Horizontal pod autoscaler
            └── _helpers.tpl           # Template helpers
```

## 🔧 Configuration

### Testnet Mode (Primary Focus)
- **Network**: `axelar-testnet-lisbon-3`
- **Mode**: Single-node validator connecting to testnet
- **Purpose**: Development and testing with real testnet
- **Features**: Automatic genesis and validator setup
- **Storage**: 50Gi for testnet sync

### Development Features
- **Local Testing**: Optimized for minikube/OrbStack/kind environments
- **Quick Setup**: Automatic node initialization
- **Metrics**: Prometheus endpoint for monitoring
- **Security**: Development-appropriate security contexts

## 📊 Key Features

### Security & Best Practices ✅
- Non-root container execution (UID 1001)
- Read-only root filesystem
- Dropped Linux capabilities
- Network policies for traffic control
- RBAC with minimal permissions
- Resource limits and requests

### High Availability ✅
- StatefulSet deployment for persistent identity
- Pod Disruption Budgets
- Configurable replicas and anti-affinity
- Persistent storage with configurable classes
- Health checks (liveness, readiness, startup)

### Monitoring & Observability ✅
- Prometheus metrics endpoint (port 26660)
- ServiceMonitor for automatic discovery
- Comprehensive logging configuration
- Resource usage monitoring
- Node sync status tracking

### Development Ready ✅
- Testnet validator node with real network connectivity
- Minikube/OrbStack/kind compatibility
- Optimized resource limits (1 CPU, 2Gi RAM)
- Enabled monitoring and security features
- Easy deployment and testing

## 📖 Detailed Documentation

## 🧪 Testing with Different Environments

### Minikube
```bash
# Start minikube with sufficient resources
minikube start --cpus=4 --memory=8192 --disk-size=50g

# Deploy the chart
helm install axelar-node ./charts/axelar-node

# Wait for pod to be ready
kubectl wait --for=condition=ready pod/axelar-node-0 --timeout=300s

# Access services via NodePort
minikube service axelar-node --url
```

### OrbStack
```bash
# OrbStack automatically provides Kubernetes
# Deploy directly
helm install axelar-node ./charts/axelar-node

# Access via localhost with NodePort mappings
# RPC: localhost:30657
# P2P: localhost:30656
# gRPC: localhost:30090
# REST: localhost:30317
```

## 📈 Monitoring Setup

The chart includes comprehensive monitoring capabilities:

```bash
# Metrics are enabled by default
# To enable ServiceMonitor for Prometheus Operator:
helm upgrade axelar-node ./charts/axelar-node \
  --set metrics.serviceMonitor.enabled=true
```

## 🤝 Contributing

This implementation is designed for development and testing purposes. For modifications:

1. Update values.yaml for configuration changes
2. Modify templates for Kubernetes resource changes
3. Update documentation for any functional changes
4. Test changes thoroughly in minikube or OrbStack environment

**Note**: This setup is for local development only. For production deployments, additional considerations for security, high availability, and network configuration would be required.

## 📚 Resources

- [Axelar Documentation](https://docs.axelar.dev/)
- [Axelar Community Repository](https://github.com/axelarnetwork/axelarate-community)
- [Node Configuration Guide](https://docs.axelar.dev/node/config-node)
- [Validator Setup Overview](https://docs.axelar.dev/validator/setup/overview)
