# Fullstack Monitoring - Kubernetes Monitoring & Logging Stack

A comprehensive, production-ready Kubernetes monitoring and logging stack packaged as a Helm chart. Combines Prometheus, Alertmanager, Grafana, kube-state-metrics, node-exporter, Elasticsearch, Filebeat, Kibana, and Microsoft Teams integration into a single deployable unit.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Helm](https://img.shields.io/badge/Helm-3.x-brightgreen.svg)
![Kubernetes](https://img.shields.io/badge/Kubernetes-1.25+-blue.svg)
[![Artifact Hub](https://img.shields.io/endpoint?url=https://artifacthub.io/badge/repository/fullstack-monitoring)](https://artifacthub.io/packages/search?repo=fullstack-monitoring)

## Architecture

```mermaid
graph TB
    subgraph DataCollection["Data Collection"]
        NS[Node Exporter / Node Metrics]
        KSM[kube-state-metrics / K8s Resource Metrics]
        FE[Filebeat / Log Shipper]
    end

    subgraph Storage["Storage"]
        ES[Elasticsearch / Log Storage & Indexing]
        PROM[(Prometheus / Metrics DB)]
    end

    subgraph Processing["Processing & Alerting"]
        AM[Alertmanager / Alert Routing]
        MSTeams[MS Teams / Notifications]
    end

    subgraph Visualization["Visualization"]
        Grafana[Grafana / Dashboards]
        Kibana[Kibana / Log Explorer]
    end

    %% Metrics flow
    NS -->|scrape| PROM
    KSM -->|scrape| PROM
    PROM -->|alerts| AM
    AM -->|notify| MSTeams

    %% Logs flow
    NS -->|logs| FE
    K8sObjects[Kubernetes Objects / Pods, Nodes, Deployments] -->|scrape| KSM

    %% Storage flow
    FE -->|index| ES

    %% Visualization flow
    PROM -->|query| Grafana
    ES -->|query| Grafana
    ES -->|explore| Kibana

    classDef collector fill:#4CAF50,color:#fff,stroke:#388E3C
    classDef storage fill:#2196F3,color:#fff,stroke:#1565C0
    classDef processing fill:#FF9800,color:#fff,stroke:#E65100
    classDef viz fill:#9C27B0,color:#fff,stroke:#6A1B9A
    classDef external fill:#607D8B,color:#fff,stroke:#37474F

    class NS,KSM,FE collector
    class ES,PROM storage
    class AM,MSTeams processing
    class Grafana,Kibana viz
    class K8sObjects external
```

## Components

| Component | Description | Default Port |
|-----------|-------------|-------------|
| **Prometheus** | Metrics collection and alerting | 9090 |
| **Alertmanager** | Alert routing and deduplication | 9093 |
| **Grafana** | Metrics visualization and dashboards | 3000 |
| **kube-state-metrics** | Kubernetes resource metrics | 8080 |
| **node-exporter** | Node-level hardware/OS metrics | 9100 |
| **Elasticsearch** | Log storage and indexing | 9200 |
| **Filebeat** | Log shipping and enrichment | - |
| **Kibana** | Log visualization and exploration | 5601 |
| **prometheus-msteams** | Microsoft Teams alert notifications | 2000 |

## Pre-configured Dashboards

The stack includes 25+ pre-configured Grafana dashboards:

- **Kubernetes Cluster Overview** - Total cluster resource usage
- **Kubernetes Nodes** - Per-node CPU, memory, disk, network
- **Kubernetes Pods** - Per-pod resource usage and status
- **Kubernetes Workloads** - Deployments, StatefulSets, DaemonSets
- **Kubernetes Namespaces** - Resource usage by namespace
- **etcd** - etcd health and performance
- **API Server** - API server latency and error rates
- **Scheduler** - Scheduler performance
- **Controller Manager** - Controller metrics
- **CoreDNS** - DNS query performance
- **Prometheus** - Prometheus self-monitoring
- **Alertmanager** - Alert routing and status
- **Grafana** - Grafana performance
- **Persistent Volumes** - PV usage and capacity
- **Kubernetes Logs (Kibana)** - Centralized log exploration

## Pre-configured Alerts

The stack includes 50+ production-ready alerting rules:

### Critical Alerts
- Pod crash looping
- Node not ready / unreachable
- PersistentVolume fault
- API server down / high latency
- etcd member communication slow
- Container OOM killed

### Warning Alerts
- Deployment replicas mismatch
- StatefulSet rollout stuck
- High CPU/memory utilization
- Disk pressure
- Quota almost full
- Container restarts

### Info Alerts
- Job not starting
- CronJob suspended
- Network unavailable

## Quick Start

### Prerequisites

- Kubernetes 1.25+
- Helm 3.x
- PersistentVolume provisioner (for storage)
- Ingress controller (optional, for external access)

### Installation

#### Default (Development)

```bash
helm repo add fullstack-monitoring https://your-org.github.io/k8s-fullstack-monitoring
helm install monitoring fullstack-monitoring/fullstack-monitoring \
  --namespace monitoring --create-namespace
```

#### Production

```bash
helm install monitoring fullstack-monitoring/fullstack-monitoring \
  --namespace monitoring --create-namespace \
  -f values-prod.yaml
```

#### Custom Values

```bash
helm install monitoring fullstack-monitoring/fullstack-monitoring \
  --namespace monitoring --create-namespace \
  --set prometheus.storage.size=100Gi \
  --set grafana.adminPassword=mySecurePassword \
  --set msteams.connectors[0].url="https://outlook.office.com/webhook/..."
```

### Uninstallation

```bash
helm uninstall monitoring --namespace monitoring
```

## Configuration

### Environment Profiles

| Profile | File | Use Case |
|---------|------|----------|
| Development | `values.yaml` (default) | Local dev, minikube, kind |
| Test | `values-test.yaml` | CI/CD pipelines, staging |
| Production | `values-prod.yaml` | Production clusters |

### Key Configuration Options

```yaml
# Prometheus
prometheus:
  storage:
    size: 50Gi           # Storage size
    storageClassName: ""  # Storage class
  retention: 30d         # Data retention period
  scrapeInterval: 15s    # Scrape interval

# Alertmanager
alertmanager:
  replicaCount: 1        # 3 for HA in production
  storage:
    size: 10Gi

# Grafana
grafana:
  adminPassword: ""      # Will be generated if empty
  persistence:
    size: 10Gi

# Elasticsearch
elasticsearch:
  master:
    replicaCount: 3      # 3-5 for production
    storage:
      size: 50Gi
  data:
    replicaCount: 3      # 3+ for production
    storage:
      size: 100Gi

# MS Teams Integration
msteams:
  connectors:
    - name: critical
      url: "https://outlook.office.com/webhook/..."
    - name: warning
      url: "https://outlook.office.com/webhook/..."
```

### Accessing Services

#### Port Forwarding

```bash
# Prometheus
kubectl port-forward svc/monitoring-prometheus 9090:9090 -n monitoring

# Grafana
kubectl port-forward svc/monitoring-grafana 3000:3000 -n monitoring

# Kibana
kubectl port-forward svc/monitoring-kibana 5601:5601 -n monitoring

# Alertmanager
kubectl port-forward svc/monitoring-alertmanager 9093:9093 -n monitoring
```

#### NodePort (Development)

```yaml
# In values.yaml or custom values file
prometheus:
  service:
    type: NodePort

grafana:
  service:
    type: NodePort

kibana:
  service:
    type: NodePort
```

#### Ingress (Production)

```yaml
# Enable ingress for external access
grafana:
  ingress:
    enabled: true
    className: nginx
    annotations:
      cert-manager.io/cluster-issuer: letsencrypt-prod
    hosts:
      - host: grafana.your-domain.com
        paths:
          - path: /
            pathType: Prefix
    tls:
      - secretName: grafana-tls
        hosts:
          - grafana.your-domain.com

kibana:
  ingress:
    enabled: true
    className: nginx
    hosts:
      - host: kibana.your-domain.com
        paths:
          - path: /
            pathType: Prefix
    tls:
      - secretName: kibana-tls
        hosts:
          - kibana.your-domain.com
```

## MS Teams Integration

1. Create an Incoming Webhook in your MS Teams channel:
   - Go to your Team -> Channels -> ... -> Connectors -> Incoming Webhook
   - Copy the webhook URL

2. Configure in Helm values:

```yaml
msteams:
  connectors:
    - name: critical
      url: "https://outlook.office.com/webhook/your-webhook-url-here"
    - name: warning
      url: "https://outlook.office.com/webhook/your-webhook-url-here"
```

Or set via command line:

```bash
helm install monitoring fullstack-monitoring/fullstack-monitoring \
  --set 'msteams.connectors[0].name=critical' \
  --set 'msteams.connectors[0].url=https://outlook.office.com/webhook/...'
```

## Security

### RBAC

All components use dedicated ServiceAccounts with least-privilege RBAC permissions.

### Network Policies

Network policies are applied to restrict:
- Prometheus can scrape all namespaces
- Grafana can reach Prometheus, Alertmanager, Elasticsearch
- Filebeat can reach Elasticsearch
- External access only through ingress

### Pod Security

Components run with restricted security contexts where possible:
- Non-root users where applicable
- Read-only root filesystems
- Dropped capabilities

## Troubleshooting

### Check Pod Status

```bash
kubectl get pods -n monitoring
kubectl get svc -n monitoring
kubectl get pvc -n monitoring
```

### View Logs

```bash
kubectl logs -n monitoring -l app.kubernetes.io/name=prometheus
kubectl logs -n monitoring -l app.kubernetes.io/name=grafana
kubectl logs -n monitoring -l app.kubernetes.io/component=filebeat
```

### Common Issues

#### PVC Pending
Ensure a default StorageClass is available:
```bash
kubectl get storageclass
```

#### Grafana Login
Find the admin password:
```bash
kubectl get secret -n monitoring monitoring-grafana -o jsonpath='{.data.admin-password}' | base64 -d
```

#### Elasticsearch Not Ready
Check JVM memory settings match your node resources:
```bash
kubectl describe pod -n monitoring -l component=elasticsearch-data
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - see [LICENSE](LICENSE) for details.

## Support

For issues and feature requests, please open an issue on GitHub.
