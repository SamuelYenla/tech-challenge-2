# EKS Monitoring and Observability

## Objective

Implement centralized infrastructure and application
monitoring using Prometheus, Grafana and Kubernetes metrics.

## Implementation

- kube-prometheus-stack Helm chart version 97.3.1
- Dedicated monitoring namespace
- Prometheus metrics collection
- Grafana visualization dashboards
- Node Exporter
- Kube State Metrics
- Custom PromQL queries
- Private dashboard access through port-forwarding

## Troubleshooting and Root Cause Analysis

### Incident 1: Grafana CrashLoopBackOff

Root cause:
The Grafana dashboard and data source sidecars exceeded
their initial 64Mi memory limits and were OOMKilled.

Resolution:
Increased sidecar memory limits to 256Mi and the main
Grafana container memory limit to 384Mi through Helm.

### Incident 2: Node Exporter FailedScheduling

Root cause:
One EKS worker node reached its maximum capacity of
11 pods.

Resolution:
Redistributed existing workloads to free a pod slot
for the Node Exporter DaemonSet.

## Verification Results

- Helm release successfully deployed at revision 3.
- Seven monitoring pods running.
- Ten monitoring containers ready.
- Three worker nodes monitored.
- Six custom Grafana dashboard panels implemented.
- Jenkins and GitOps namespaces monitored independently.

## Cost Considerations

- Six-hour Prometheus retention.
- Sixty-second scrape interval.
- No dedicated public monitoring load balancer.
- No persistent monitoring storage.
- Explicit CPU and memory allocations.

## Reproducibility

Dashboard configuration is preserved in:

monitoring/dashboards/tc2-eks-observability.json
