# Axelar Node Helm Chart

A production-ready Helm chart for deploying Axelar blockchain nodes on Kubernetes.

## Version Information

- **Chart Version**: 0.1.0
- **Axelar Core Version**: v1.2.1
- **Network**: axelar-local-testnet (Local validator testnet)

### Why v1.2.1?

This version is specifically chosen for:
- ✅ Local testnet compatibility for development
- ✅ Validator node functionality with consensus participation
- ✅ Required features for cross-chain operations
- ✅ Compatibility with `axelar-local-testnet` chain

## Quick Start

```bash
# Install the chart
helm install axelar-node ./charts/axelar-node --namespace axelar --create-namespace

# Check deployment status
kubectl get pods -n axelar
kubectl logs -f axelar-node-0 -n axelar

# Check sync status
kubectl exec axelar-node-0 -n axelar -- axelard status --home /axelar/.axelar_testnet
```

## Monitoring

Access Prometheus metrics:
```bash
kubectl port-forward axelar-node-0 26660:26660 -n axelar
curl http://localhost:26660/metrics
```

This Helm chart deploys an Axelar blockchain node on Kubernetes, following security best practices and production-ready configurations.

## Prerequisites

- Kubernetes 1.20+
- Helm 3.2.0+
- PV provisioner support in the underlying infrastructure
- At least 500Gi of storage for blockchain data

## Installing the Chart

To install the chart with the release name `axelar-node`:

```bash
helm install axelar-node ./charts/axelar-node
```

The command deploys Axelar node on the Kubernetes cluster in the default configuration. The [Parameters](#parameters) section lists the parameters that can be configured during installation.

## Uninstalling the Chart

To uninstall/delete the `axelar-node` deployment:

```bash
helm delete axelar-node
```

The command removes all the Kubernetes components associated with the chart and deletes the release.

## Parameters

### Global parameters

| Name                      | Description                                     | Value |
| ------------------------- | ----------------------------------------------- | ----- |
| `global.imageRegistry`    | Global Docker image registry                    | `""`  |
| `global.imagePullSecrets` | Global Docker registry secret names as an array| `[]`  |
| `global.storageClass`     | Global StorageClass for Persistent Volume(s)   | `""`  |

### Common parameters

| Name                | Description                                        | Value           |
| ------------------- | -------------------------------------------------- | --------------- |
| `nameOverride`      | String to partially override axelar-node.name     | `""`            |
| `fullnameOverride`  | String to fully override axelar-node.fullname     | `""`            |
| `commonLabels`      | Labels to add to all deployed objects             | `{}`            |
| `commonAnnotations` | Annotations to add to all deployed objects        | `{}`            |

### Axelar Node Image parameters

| Name                | Description                          | Value                    |
| ------------------- | ------------------------------------ | ------------------------ |
| `image.registry`    | Axelar Node image registry           | `docker.io`              |
| `image.repository`  | Axelar Node image repository         | `axelarnet/axelar-core`  |
| `image.tag`         | Axelar Node image tag                | `v1.2.1`                |
| `image.pullPolicy`  | Axelar Node image pull policy        | `IfNotPresent`           |
| `image.pullSecrets` | Axelar Node image pull secrets       | `[]`                     |

### Axelar Node Configuration parameters

| Name                              | Description                                    | Value                                           |
| --------------------------------- | ---------------------------------------------- | ----------------------------------------------- |
| `config.network`                  | Network to join [mainnet\|testnet]            | `testnet`                                       |
| `config.chainId`                  | Chain ID for the network                       | `axelar-local-testnet`                       |
| `config.moniker`                  | Node moniker/name                              | `axelar-node`                                   |
| `config.seeds`                    | Comma-separated list of seed nodes            | `ade4d8bc8cbe014af6ebdf3cb7b1e9ad36f412c0@testnet-seeds.polkachu.com:15156` |
| `config.pruning`                  | Pruning strategy                               | `everything`                                    |
| `config.logLevel`                 | Log level                                      | `info`                                          |

### Security Context

| Name                                    | Description                                      | Value   |
| --------------------------------------- | ------------------------------------------------ | ------- |
| `podSecurityContext.enabled`            | Enabled Axelar Node pods' Security Context      | `true`  |
| `podSecurityContext.fsGroup`            | Set Axelar Node pod's Security Context fsGroup  | `1001`  |
| `containerSecurityContext.enabled`     | Enabled containers' Security Context            | `true`  |
| `containerSecurityContext.runAsUser`   | Set containers' Security Context runAsUser      | `1001`  |
| `containerSecurityContext.runAsNonRoot`| Set containers' Security Context runAsNonRoot   | `true`  |
| `containerSecurityContext.privileged`  | Set containers' Security Context privileged     | `false` |
| `containerSecurityContext.readOnlyRootFilesystem` | Set containers' Security Context readOnlyRootFilesystem | `true` |

### Service parameters

| Name                     | Description                      | Value       |
| ------------------------ | -------------------------------- | ----------- |
| `service.type`           | Axelar Node service type         | `ClusterIP` |
| `service.ports.rpc`      | Axelar Node RPC service port     | `26657`     |
| `service.ports.p2p`      | Axelar Node P2P service port     | `26656`     |
| `service.ports.grpc`     | Axelar Node gRPC service port    | `9090`      |
| `service.ports.rest`     | Axelar Node REST service port    | `1317`      |

### Persistence parameters

| Name                        | Description                              | Value           |
| --------------------------- | ---------------------------------------- | --------------- |
| `persistence.enabled`       | Enable persistence using Persistent Volume Claims | `true`    |
| `persistence.storageClass`  | Storage class of backing PVC             | `""`            |
| `persistence.accessModes`   | Persistent Volume Access Modes          | `["ReadWriteOnce"]` |
| `persistence.size`          | Size of data volume                      | `500Gi`         |

### Resource parameters

| Name                       | Description                               | Value     |
| -------------------------- | ----------------------------------------- | --------- |
| `resources.limits.cpu`     | The resources limits for containers      | `2000m`   |
| `resources.limits.memory`  | The resources limits for containers      | `4Gi`     |
| `resources.requests.cpu`   | The requested resources for containers   | `1000m`   |
| `resources.requests.memory`| The requested resources for containers   | `2Gi`     |

### Monitoring parameters

| Name                                  | Description                        | Value   |
| ------------------------------------- | ---------------------------------- | ------- |
| `metrics.enabled`                     | Enable Prometheus metrics         | `false` |
| `metrics.serviceMonitor.enabled`      | Enable ServiceMonitor              | `false` |
| `metrics.serviceMonitor.namespace`    | ServiceMonitor namespace           | `""`    |

### RBAC parameters

| Name                | Description                          | Value   |
| ------------------- | ------------------------------------ | ------- |
| `rbac.create`       | Specifies whether RBAC should be created | `false` |
| `serviceAccount.create` | Specifies whether a ServiceAccount should be created | `true` |

## Security Features

This Helm chart implements several security best practices:

1. **Non-root containers**: Runs as user ID 1001
2. **Read-only root filesystem**: Prevents runtime modifications
3. **Security contexts**: Drops all capabilities, disables privilege escalation
4. **Network policies**: Restricts network access (when enabled)
5. **RBAC**: Minimal required permissions
6. **Resource limits**: Prevents resource exhaustion
7. **Pod Disruption Budgets**: Ensures availability during updates

## Monitoring

The chart includes built-in support for Prometheus metrics:

- Enable metrics collection with `metrics.enabled=true`
- Use ServiceMonitor for automatic Prometheus discovery
- Metrics are exposed on port 26660

## Networking

The chart creates two services:
- Regular service for client connections
- Headless service for peer discovery in StatefulSet

## Storage

- Uses StatefulSet with persistent volume claims
- Configurable storage class and size
- Supports existing PVC claims

## State Sync

State sync can be enabled for faster initial synchronization:

```yaml
config:
  stateSync:
    enable: true
    rpcServers: ["https://rpc1.example.com:443", "https://rpc2.example.com:443"]
    trustHeight: 1000000
    trustHash: "0x..."
```

## Examples

### Minimal testnet deployment

```yaml
config:
  network: testnet
  moniker: "my-axelar-node"
persistence:
  size: 100Gi
resources:
  requests:
    cpu: 500m
    memory: 1Gi
  limits:
    cpu: 1000m
    memory: 2Gi
```

### Production deployment with monitoring

```yaml
config:
  network: mainnet
  moniker: "prod-axelar-node"
  pruning: "custom"
  pruningKeepRecent: "100"
  pruningInterval: "10"

persistence:
  size: 1Ti
  storageClass: "fast-ssd"

resources:
  requests:
    cpu: 2000m
    memory: 4Gi
  limits:
    cpu: 4000m
    memory: 8Gi

metrics:
  enabled: true
  serviceMonitor:
    enabled: true

networkPolicy:
  enabled: true

pdb:
  create: true
  minAvailable: 1
```

## Troubleshooting

1. **Node won't start**: Check genesis file download and validation
2. **Sync issues**: Verify seed nodes and network connectivity
3. **Storage issues**: Ensure sufficient disk space and proper PVC configuration
4. **Resource constraints**: Monitor CPU and memory usage, adjust limits as needed

For more information, visit the [Axelar documentation](https://docs.axelar.dev/).