# Yggdrasil Infra (Platform Engineering & SRE)

[![CI](https://github.com/Yggdrasil-Java/yggdrasil-infra/actions/workflows/ci.yml/badge.svg)](https://github.com/Yggdrasil-Java/yggdrasil-infra/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/Yggdrasil-Java/yggdrasil-infra)](https://github.com/Yggdrasil-Java/yggdrasil-infra/releases)
[![Kubernetes Helm](https://img.shields.io/badge/Helm-v3-0B6E4F)](charts/yggdrasil/Chart.yaml)
[![Terraform AWS](https://img.shields.io/badge/Terraform-AWS%20sa--east--1-5C4EE5)](terraform/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Production-grade **Platform Engineering, Kubernetes Helm, AWS Terraform (`sa-east-1`), Grafana LGTM Observability, SRE Alerting, and k6 SLA Load Testing** repository for the **Yggdrasil** real-time decision engine.

## Ecosystem

| Repository | Purpose |
| --- | --- |
| **[yggdrasil-core](https://github.com/Yggdrasil-Java/yggdrasil-core)** | Pure Java 25 rule engine, 47 operators, RAM profiling, Virtual Threads backtesting |
| **[yggdrasil-backend](https://github.com/Yggdrasil-Java/yggdrasil-backend)** | Spring Boot 4 DDD REST API, SQLite/MongoDB, L1/L2 cache, JWT RBAC, 4-Eyes, OTLP |
| **[yggdrasil-frontend](https://github.com/Yggdrasil-Java/yggdrasil-frontend)** | Angular 19 visual studio, Rule Chip Studio, BPMN 2.0 flow, 7-step Wizard, APM |
| **[yggdrasil-infra](https://github.com/Yggdrasil-Java/yggdrasil-infra)** | Docker Compose, Kubernetes Helm Chart, AWS Terraform (`sa-east-1`), LGTM alerts, k6 |

## Architecture Overview (`sa-east-1` Multi-AZ)

```mermaid
flowchart LR
  User["Clients & Payment Gateways"] --> ALB["AWS ALB + ACM TLS + WAF"]
  ALB --> FE["yggdrasil-frontend (Nginx non-root, HPA, PDB)"]
  ALB --> BE["yggdrasil-backend (Java 25 jlink, HPA, PDB, Zero-Downtime)"]
  FE --> BE
  BE --> DocDB["Amazon DocumentDB (TLS + KMS, Isolated Subnets)"]
  BE --> Redis["ElastiCache Redis 7 (TLS + Auth + Streams)"]
  BE --> SM["AWS Secrets Manager (via External Secrets + IRSA)"]
  BE --> S3["Amazon S3 Backups (Versioned + KMS)"]
  BE --> OTLP["OpenTelemetry OTLP -> Grafana LGTM (Prometheus, Tempo, Loki)"]
```

## Repository Layout

```text
yggdrasil-infra/
├── docker/                    # Docker Compose (single-node SQLite + cluster MongoDB/Redis + LGTM)
├── charts/yggdrasil/          # Hardened Helm Chart (HPA, PDB, Zero-Trust NetworkPolicy, ExternalSecrets, Probes)
│   ├── values-dev.yaml        # Local/kind: SQLite PVC + NGINX Ingress + in-cluster LGTM
│   ├── values-staging.yaml    # AWS EKS: DocumentDB + Redis + ALB/ACM + ExternalSecrets + OTLP
│   └── values-prod.yaml       # AWS EKS HA: 3+ replicas, WAF, TLS 1.3, ServiceMonitor & PrometheusRule
├── kind/                      # Multi-node local Kubernetes cluster config
├── terraform/
│   ├── modules/               # vpc (3 AZs), eks, documentdb, elasticache-redis, secrets-manager, s3-backups, iam-irsa
│   └── environments/          # dev, staging, prod (AWS sa-east-1, remote S3 + DynamoDB lock)
├── observability/
│   ├── grafana/               # 3 pre-provisioned dashboards (APM RED/Apdex, Engine Overview, JVM/Traces)
│   └── alerts/                # PrometheusRule & Grafana Alerting (SLA > 1s, 5xx > 1%, Heap, DLQ)
└── load-tests/                # k6 smoke & SLA < 1s stress test suites
```

## Quick Start

### 1. Docker Compose (Local / Staging)
```bash
make compose-up        # Single-node (SQLite + Grafana LGTM)
make compose-cluster   # Cluster mode (MongoDB + Redis Streams + Grafana LGTM)
```

### 2. Local Kubernetes (`kind` + Helm)
```bash
make kind-up
make helm-lint
make kubeconform
```

### 3. AWS Multi-AZ Infrastructure (`sa-east-1`)
```bash
cd terraform/environments/prod
cp backend.hcl.example backend.hcl
terraform init -backend-config=backend.hcl
terraform plan
```

### 4. Validate `< 1s` SLA with k6
```bash
YGGDRASIL_API_KEY=ygg_your_key make k6-sla
```
