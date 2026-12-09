# Cybersecurity and Governance Architecture

## Overview

The Team 4 Incident Tracking Application operates within a three-node k3d Kubernetes cluster hosted on a RHEL VM. The solution integrates application hosting, cybersecurity controls, monitoring, persistent storage, database backups, automated deployment, and compliance evidence collection.

## Architecture Diagram

```mermaid
flowchart TD
    GH["GitHub Repository"]
    USER["Application Client"]

    subgraph VM["RHEL Virtual Machine"]
        AUTO["Rebuild / Checkpoint / Destroy Scripts"]

        subgraph K3D["k3d Cluster - 1 Server and 2 Agents"]
            NG["Nginx LoadBalancer"]
            FL["Flask REST API - 3 Replicas"]
            DB["PostgreSQL"]
            DBPVC[("Database PVC")]

            subgraph MON["Monitoring Namespace"]
                PROM["Prometheus"]
                KSM["kube-state-metrics"]
            end

            subgraph BACKUP["Backup Namespace"]
                MINIO["MinIO - Restic Repository"]
                BPVC[("Backup PVC")]
            end

            SEC["RBAC / NetworkPolicies / SecurityContext"]

            NG --> FL
            FL --> DB
            DB --> DBPVC
            PROM -.-> FL
            PROM -.-> KSM
            MINIO --> BPVC
            SEC -.-> FL
        end

        BK["Backup Script - pg_dump and Restic"]
        AUDIT["Evidence Collection Script"]
        SCAN["Trivy / Gitleaks / Checkov / kube-score"]
        TEST["RBAC and NetworkPolicy Tests"]
        EVID["Timestamped Security Evidence"]

        AUTO --> K3D
        DB --> BK
        BK --> MINIO
        AUDIT --> SCAN
        AUDIT --> TEST
        SCAN --> EVID
        TEST --> EVID
    end

    GH --> AUTO
    GH --> SCAN
    USER --> NG

    classDef app fill:#2563eb,color:#fff,stroke:#1d4ed8
    classDef security fill:#15803d,color:#fff,stroke:#166534
    classDef monitoring fill:#b45309,color:#fff,stroke:#92400e
    classDef backup fill:#7c3aed,color:#fff,stroke:#6d28d9
    classDef automation fill:#475569,color:#fff,stroke:#334155

    class NG,FL,DB app
    class SEC,AUDIT,SCAN,TEST,EVID security
    class PROM,KSM monitoring
    class MINIO,BPVC,BK backup
    class GH,AUTO automation
```

## Infrastructure Components

| Component | Purpose |
|---|---|
| RHEL VM | Hosts the container and Kubernetes environment |
| Docker | Container runtime supporting k3d |
| k3d | Manages the three-node Kubernetes cluster |
| Nginx | Application entry point and reverse proxy |
| Flask | REST API with three application replicas |
| PostgreSQL | Persistent incident record storage |
| Prometheus | Application and infrastructure monitoring |
| kube-state-metrics | Kubernetes resource metrics |
| MinIO | S3-compatible backup repository storage |
| Restic | Database backup and snapshot management |
| Persistent Volume Claims | Database and backup storage |

## Application Data Flow

1. Clients send HTTP requests to Nginx.
2. Nginx forwards requests to the Flask service.
3. Flask processes requests using its application replicas.
4. Flask reads and writes incident records in PostgreSQL.
5. PostgreSQL stores records using persistent storage.

Prometheus collects application and Kubernetes metrics.

The backup automation creates PostgreSQL dumps and stores Restic snapshots in the MinIO repository.

## Cybersecurity Controls

### Container Security

- Updated container packages to reduce vulnerabilities.
- Configured Flask to run as a non-root user.
- Corrected application file permissions.
- Disabled privilege escalation.
- Dropped unnecessary Linux capabilities.
- Configured a read-only root filesystem.
- Configured resource requests, limits, and health probes.

### Identity and Access Management

- Dedicated Flask ServiceAccount.
- Least-privilege Role and RoleBinding.
- Eight authorization checks to validate expected access.

### Network Security

- Default-deny network policy.
- Explicit ingress access to Nginx.
- Nginx-to-Flask communication.
- Flask-to-PostgreSQL communication.
- Prometheus-to-Flask monitoring access.
- Four connectivity tests to verify allowed and blocked traffic.

### Vulnerability and Configuration Management

- Trivy container image and manifest scanning.
- Checkov configuration scanning.
- kube-score Kubernetes workload analysis.
- Gitleaks repository history scanning.
- Documented finding-specific false-positive exceptions.

## Governance and Evidence

The evidence collection script gathers security reports, workload configuration, authorization results, network connectivity tests, and application health results.

The collected evidence supports the control matrix, risk register, and three security policies.

The evidence validation script verifies required security and application checks.

## Automated Deployment and Recovery

| Script | Purpose |
|---|---|
| rebuild.sh | Creates and deploys a fresh environment |
| checkpoint.sh | Validates environment health |
| destroy.sh | Removes the authorized Team 4 cluster |
| scripts/deploy-app.sh | Builds and deploys the application |
| scripts/deploy-monitoring.sh | Deploys Prometheus |
| scripts/deploy-backup.sh | Deploys MinIO |
| scripts/backup-database.sh | Creates Restic backups |
| scripts/optimize-database.sh | Configures database optimization |
| scripts/validate-evidence.sh | Validates security evidence |

The rebuild process integrates application deployment, database seeding, monitoring, backup creation, security evidence collection, and environment validation.

## Recorded Validation Results

| Metric | Result |
|---|---|
| HIGH and CRITICAL image findings | 130 to 59 |
| CRITICAL image findings | 1 to 0 |
| Trivy manifest findings | 53 to 41 |
| RBAC authorization checks | 8/8 PASS |
| Network isolation tests | 4/4 PASS |
| Flask replicas | 3 |
| Database seed records | 50,000 |
| Prometheus targets | 10/10 UP |
| Gitleaks unresolved findings | 0 |
| Original full evidence collection | 16.458 seconds |
| December 6 automated rebuild | 172.643 seconds |
| Environment checkpoint | PASS |

Results represent recorded implementation and rehearsal measurements. Future results may vary.

## Limitations

- Remaining HIGH vulnerabilities require continued review.
- Scanner results may vary with database and tool updates.
- Prometheus persistent storage is disabled.
- Cluster-local backups require external preservation before complete cluster deletion.
- Automated rebuild creates fresh synthetic records rather than restoring historical application data.
- Historical backup restoration remains untested.
- External repository availability may affect rebuild time.
- Independent QA and formal risk acceptance require review.
- Course acceptance of the custom checkpoint and automated backup port-forward procedure remains unconfirmed.

No additional paid infrastructure was introduced.

## Related Documentation

- [Runbook](RUNBOOK.md)
- [Control Matrix](controls.csv)
- [Risk Register](risk-register.md)
- [Security Policies](policies/)
- [Security Evidence](evidence/)
- [Rebuild Gaps](REBUILD-GAPS.md)
- [Tool Versions](TOOL-VERSIONS.txt)
- [Final QA Report](../../docs/qa-report-final.md)
