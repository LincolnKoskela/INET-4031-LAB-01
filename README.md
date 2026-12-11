<div align="center">

# Team 4 — The Technologist Masterz

### Cybersecurity Governance & Compliance

**Incident Tracking Application**

![Kubernetes](https://img.shields.io/badge/Kubernetes-k3d-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)
![Python](https://img.shields.io/badge/Python-Flask-3776AB?style=for-the-badge&logo=python&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-Reverse_Proxy-009639?style=for-the-badge&logo=nginx&logoColor=white)

![Prometheus](https://img.shields.io/badge/Prometheus-Monitoring-E6522C?style=flat-square&logo=prometheus&logoColor=white)
![MinIO](https://img.shields.io/badge/MinIO-Object_Storage-C72E49?style=flat-square)
![Restic](https://img.shields.io/badge/Restic-Backups-475569?style=flat-square)
![Security](https://img.shields.io/badge/Security-Trivy_%7C_Gitleaks_%7C_Checkov-0F766E?style=flat-square)

[Demonstration](#demonstration-schedule) · [Validation Results](#rehearsal-validation-results) · [Architecture](#system-architecture) · [Team](#team-members)

</div>

---

## Project Overview

A Kubernetes-based incident tracking REST API integrating automated deployment, workload hardening, least-privilege access, network segmentation, monitoring, database backups, and compliance evidence collection.


### Environment Configuration

| Parameter | Value |
|---|---|
| Application | Incident Tracking Application |
| Team | Team 4 |
| Cluster | `myapp` |
| Kubernetes context | `k3d-myapp` |
| Assigned subnet | `100.97.4.0/24` |
| GitHub branch | `main` |
| Demonstration duration | 15–20 minutes |

## Quick Navigation

[Preparation](#preparation--clone-the-github-repository) · [Step 1](#step-1--run-the-environment-checkpoint) · [Step 2](#step-2--show-the-solution-is-complete-and-functional) · [Step 3](#step-3--delete-the-environment) · [Step 4](#step-4--rebuild-the-environment-from-github) · [Step 5](#step-5--re-run-the-environment-checkpoint) · [Step 6](#step-6--show-the-rebuilt-solution-is-complete-and-functional) · [Step 7](#step-7--final-environment-teardown)

---

## How to run this

The application is deployed and verified using the automated rebuild and checkpoint scripts on an authorized, prepared RHEL environment.

- [Environment preparation](#preparation--clone-the-github-repository)
- [Automated rebuild instructions](#step-4--rebuild-the-environment-from-github)
- [Environment verification](#step-5--re-run-the-environment-checkpoint)
- [Operational runbook](capstone/cybersecurity-governance/RUNBOOK.md)
- [Final capstone deliverables](#final-capstone-deliverables)

Follow the prerequisites and safety instructions before executing the rebuild or teardown scripts.

## Demo Schedule
| Step | Demonstration Requirement | Time |
|---|---|---|
| 1 | Run Environment CheckPoint | 1 minute |
| 2 | Demonstrate functional solution | 4 minutes |
| 3 | Delete environment | 1 minute |
| 4 | Rebuild environment from GitHub | 4 minutes |
| 5 | Re-run Environment CheckPoint | 1 minute |
| 6 | Demonstrate rebuilt solution | 3 minutes |
| 7 | Final environment teardown | 1 minute |
| | Total | 15 minutes |

---

## Preparation — Clone the GitHub Repository
Perform this preparation before beginning the timed demonstration.

```bash
cd "$HOME"

DEMO_DIR="$HOME/team4-demo-$(date +%Y%m%d-%H%M%S)"

git clone --branch main \
    git@github.com:LincolnKoskela/INET-4031-LAB-01.git \
    "$DEMO_DIR"

cd "$DEMO_DIR"

git rev-parse HEAD
```

### Expected Result
- Repository successfully cloned from GitHub.
- Current directory is the newly cloned repository.
- Git displays the current commit hash.
- Automation scripts are available.

Verify the automation scripts:

```bash
ls -l checkpoint.sh destroy.sh rebuild.sh
```

### Expected Result
All three scripts exist and have executable permissions.

---

# Step 1 — Run the Environment CheckPoint
**Objective:** Demonstrate that the existing environment is healthy
before performing the teardown and rebuild.

The Environment CheckPoint verifies that our Kubernetes
infrastructure, application, database, monitoring, backup
infrastructure, and required security configurations are healthy.

### Execute
```bash
time ./checkpoint.sh
```

### Expected Result
```text
\===== TEAM 4 ENVIRONMENT CHECKPOINT =====

\===== KUBERNETES NODES =====
k3d-myapp-agent-0    Ready
k3d-myapp-agent-1    Ready
k3d-myapp-server-0   Ready

\===== APPLICATION DEPLOYMENTS =====
deployment "db" successfully rolled out
deployment "flask" successfully rolled out
deployment "nginx" successfully rolled out

\===== MONITORING =====
deployment "prometheus-server" successfully rolled out
deployment "prometheus-kube-state-metrics" successfully rolled out

\===== BACKUP INFRASTRUCTURE =====
deployment "minio" successfully rolled out

\===== PERSISTENT STORAGE =====
db-data: PASS
minio-data: PASS

\===== APPLICATION HEALTH =====
{"status":"ok"}

\===== DATABASE CONNECTIVITY =====
Incident records: 50000 or more

\===== WORKLOAD SECURITY =====
Flask security context: PASS

\===== RBAC =====
RBAC: PASS

CORE ENVIRONMENT CHECKPOINT: PASS
```

**Practice runtime:** 2.787 seconds.

---

# Step 2 — Show the Solution Is Complete and Functional
**Objective:** Demonstrate application functionality, monitoring,
database optimization, and cybersecurity controls.

## 2.1 — Verify Application Health
### Execute
```bash
APP_IP=$(kubectl --context k3d-myapp get svc nginx \
    -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

echo "Application endpoint: http://$APP_IP"

curl -fsS "http://$APP_IP/health"

echo ""
```

### Expected Result
```text
Application endpoint: http://100.97.4.2
{"status":"ok"}
```

The assigned application IP may be another available node
address within the Team 4 subnet.

---

## 2.2 — Retrieve Existing Incidents

**Objective:** The application successfully retrieves incident records from
PostgreSQL through the Flask REST API and Nginx reverse proxy.

### Execute
```bash
curl -fsS "http://$APP_IP/incidents" | jq '.[0:3]'
```

### Expected Result
The application returns three existing incident records in
JSON format.

Example:

```json
[
  {
    "id": 15849,
    "title": "SSL certificate expiring soon",
    "status": "in_progress",
    "description": "Auto-generated seed record for load testing"
  }
]
```

Actual incident IDs, timestamps, descriptions, and statuses
will vary.

---

## 2.3 — Create and Verify a New Incident

**Objective:** This verifies that the application can both retrieve and
create incident records and that newly created records are
persisted in PostgreSQL.

### Execute
```bash
DEMO_TITLE="Team 4 Demo $(date +%s)"

curl -fsS -X POST "http://$APP_IP/incidents" \
    -H "Content-Type: application/json" \
    -d "{\"title\":\"$DEMO_TITLE\",\"description\":\"Live capstone demonstration\",\"status\":\"open\"}" \
    | jq .
```

### Expected Result
```json
{
  "id": 50001,
  "title": "Team 4 Demo <timestamp>",
  "description": "Live capstone demonstration",
  "status": "open",
  "created_at": "<timestamp>"
}
```

The incident ID and timestamps will vary.

### Verify Database Persistence
```bash
kubectl --context k3d-myapp exec deployment/db -- \
    psql -U appuser -d statustracker \
    -c "SELECT id, title, status FROM incidents WHERE title='$DEMO_TITLE';"
```

### Expected Result
```text
  id   |          title          | status
-------+-------------------------+--------
 50001 | Team 4 Demo <timestamp> | open
(1 row)
```

---

## 2.4 — Demonstrate Database Optimization

**Objective:** The database contains an additional index to support
incident queries involving status and creation time.

### Execute
```bash
kubectl --context k3d-myapp exec deployment/db -- \
    psql -U appuser -d statustracker \
    -c "SELECT indexname FROM pg_indexes WHERE tablename='incidents';"
```

### Expected Result
```text
          indexname
------------------------------
 incidents_pkey
 idx_incidents_status_created
(2 rows)
```

---

## 2.5 — Demonstrate Prometheus Monitoring

**Objective:** Prometheus successfully collects metrics from all three
Flask replicas, providing visibility into application
health and HTTP request activity.

### Execute
```bash
kubectl --context k3d-myapp get --raw \
    '/api/v1/namespaces/monitoring/services/prometheus-server:80/proxy/api/v1/targets' \
    | jq '{
        total: (.data.activeTargets | length),
        healthy: ([.data.activeTargets[] | select(.health == "up")] | length),
        flask_healthy: ([.data.activeTargets[] | select(.labels.service == "flask" and .health == "up")] | length)
    }'
```

### Expected Result
```json
{
  "total": 10,
  "healthy": 10,
  "flask_healthy": 3
}
```

### Verify Flask Metrics Collection
```bash
kubectl --context k3d-myapp get --raw \
    '/api/v1/namespaces/monitoring/services/prometheus-server:80/proxy/api/v1/query?query=flask_http_request_duration_seconds_count' \
    | jq '.data.result[] | {
        instance: .metric.instance,
        path: .metric.path,
        status: .metric.status,
        requests: .value[1]
    }'
```

### Expected Result
Prometheus returns Flask HTTP request metrics, including
request paths, HTTP status codes, and request counts.

Example:

```json
{
  "instance": "10.42.1.5:5000",
  "path": "/health",
  "status": "200",
  "requests": "46"
}
```

---

## 2.6 — Demonstrate Cybersecurity and Compliance

**Objective:** Our cybersecurity governance solution implements container
hardening, least-privilege access, network segmentation,
vulnerability scanning, repository secret scanning, and
automated compliance evidence collection.

Remaining findings are documented for risk review rather
than represented as eliminated.

### Execute Security Evidence Collection
```bash
export TEAM_REPO_REMOTE="git@github.com:LincolnKoskela/INET-4031-LAB-01.git"

time ./capstone/cybersecurity-governance/collect-evidence.sh
```

### Expected Result
```text
nodes: exit code 0
pods: exit code 0
deployment: exit code 0
networkpolicies: exit code 0
workload-identity: exit code 0
trivy-image: exit code 0
trivy-manifests: exit code 0
kube-score: exit code 1
checkov-manifests: exit code 1
checkov-infrastructure: exit code 1
gitleaks: exit code 0
health: exit code 0

Elapsed time: 20 seconds
Evidence directory: <timestamped evidence directory>
Runtime target: PASS
```

Checkov and kube-score reported remaining findings during
the rehearsal. These results are reviewed through the
security control matrix and risk register.

### Validate Security Evidence
```bash
EVIDENCE=$(find capstone/cybersecurity-governance/evidence \
    -mindepth 1 -maxdepth 1 -type d \
    -name '20??-??-??-??????' | sort | tail -n 1)

echo "Validating: $EVIDENCE"

./scripts/validate-evidence.sh "$EVIDENCE"
```

### Expected Result
```text
\===== VALIDATING RBAC =====
RBAC: 8/8 PASS

\===== VALIDATING NETWORK ISOLATION =====
Network isolation: 4/4 PASS

\===== VALIDATING IMAGE SECURITY =====
Critical image vulnerabilities: 0

Runtime target: PASS

SECURITY EVIDENCE VALIDATION: PASS
```

### Demonstrate Security Improvements
| Security Metric | Before Remediation | After Remediation |
|---|---:|---:|
| HIGH image vulnerabilities | 129 | 59 |
| CRITICAL image vulnerabilities | 1 | 0 |
| Total HIGH and CRITICAL image vulnerabilities | 130 | 59 |
| Trivy manifest findings | 53 | 41 |
| Checkov manifest failed checks | 67 | 55 |
| kube-score critical findings | 27 | 25 |

These are the recorded before-and-after remediation results.
Future scanner results may change as vulnerability databases
are updated.

---

# Step 3 — Delete the Environment
**Objective:** Demonstrate that the existing Kubernetes environment
can be safely removed using automated teardown.

The teardown script verifies the repository, cluster name,
and assigned subnet before deleting our environment.

> [!WARNING]
> This operation deletes Team 4's Kubernetes cluster, workloads, and persistent storage. Confirm authorization and preserve any required data before proceeding.

### Execute
```bash
time ./destroy.sh
```

When prompted, enter:

```text
DELETE-myapp
```

### Expected Result
```text
\===== TEAM 4 ENVIRONMENT TEARDOWN =====

Cluster: myapp
Subnet: 100.97.4.0/24

Successfully deleted cluster myapp!

Teardown completed in 5 seconds.

TEAM 4 TEARDOWN: PASS
```

### Verify Environment Deletion
```bash
k3d cluster list
```

### Expected Result
```text
NAME     SERVERS   AGENTS   LOADBALANCER
```

The `myapp` cluster must no longer appear.

Other teams' clusters must remain untouched. The exact list
of other active clusters may vary during the demonstration.

**Practice runtime:** 5 seconds,


---

# Step 4 — Rebuild the Environment from GitHub
**Objective:** Demonstrate that the complete solution can be
reproduced using version-controlled automation.

## 4.1 — Clone a Fresh Copy of the Repository
### Execute
```bash
cd "$HOME"

REBUILD_DIR="$HOME/team4-rebuild-$(date +%Y%m%d-%H%M%S)"

git clone --branch main \
    git@github.com:LincolnKoskela/INET-4031-LAB-01.git \
    "$REBUILD_DIR"

cd "$REBUILD_DIR"

git rev-parse HEAD
```

### Expected Result
```text
Cloning into '/home/<user>/team4-rebuild-<timestamp>'...

Receiving objects: 100%
Resolving deltas: 100%

<current commit hash>
```

This demonstrates that the rebuild uses a fresh copy of the
repository rather than relying on locally modified source files.

---

## 4.2 — Execute the Automated Rebuild

**Objective:** The entire environment is recreated using a single master
automation script. Application deployment, security controls,
monitoring, backups, and compliance validation are integrated
into the rebuild workflow.

The measured rebuild completed in approximately 2 minutes
and 53 seconds ya

The rebuild creates a fresh seeded database rather than
restoring historical incident records.

### Execute
```bash
set -o pipefail

time ./rebuild.sh 2>&1 | tee "$HOME/team4-demo-rebuild.log"
```

No manual configuration should be necessary during the
successful rebuild.

### Automated Rebuild Sequence
The master rebuild script performs the following operations:

1. Validates required tools and dependencies.
2. Creates the Kubernetes cluster.
3. Builds the Flask container image.
4. Imports the image into Kubernetes.
5. Generates application credentials.
6. Deploys service accounts and RBAC.
7. Deploys NetworkPolicies.
8. Deploys PostgreSQL.
9. Deploys three Flask replicas.
10. Deploys Nginx.
11. Seeds the database with 50,000 incident records.
12. Configures database optimizations.
13. Deploys Prometheus.
14. Deploys MinIO.
15. Initializes the Restic backup repository.
16. Creates a database backup.
17. Verifies application health.
18. Collects cybersecurity and compliance evidence.
19. Validates required security evidence.
20. Runs the Environment CheckPoint.
21. Reports the total rebuild runtime.

### Expected Result
```text
\===== TEAM 4 AUTOMATED REBUILD =====

\===== PREFLIGHT CHECKS =====

\===== PROVISIONING KUBERNETES =====
Cluster 'myapp' created successfully!

\===== APPLICATION AND SECURITY =====
Application deployment completed.

\===== DATABASE SEEDING =====
done: inserted 50000 rows

\===== CONFIGURING DATABASE OPTIMIZATIONS =====
Database optimization completed.

\===== MONITORING =====
Monitoring deployment completed.

\===== BACKUP INFRASTRUCTURE =====
MinIO deployment completed.

\===== DATABASE BACKUP =====
Database backup completed.

\===== APPLICATION HEALTH =====
{"status":"ok"}

\===== SECURITY AND COMPLIANCE AUDIT =====
Runtime target: PASS

\===== VALIDATING SECURITY EVIDENCE =====
RBAC: 8/8 PASS
Network isolation: 4/4 PASS
Critical image vulnerabilities: 0
SECURITY EVIDENCE VALIDATION: PASS

\===== ENVIRONMENT CHECKPOINT =====
CORE ENVIRONMENT CHECKPOINT: PASS

Rebuild workflow completed in 173 seconds.

Runtime target: PASS
```

### Run through practice data
| Metric | Target | Actual Result |
|---|---|---|
| Complete rebuild | 4 minutes | 2:53 |
| Manual rebuild interventions | 0 | 0 |

---

# Step 5 — Re-Run the Environment CheckPoint
**Objective:** Independently verify that the newly rebuilt
environment is healthy.

The independent CheckPoint confirms that the environment
has been successfully recreated and that the required
application and security configurations are present.

### Execute
```bash
time ./checkpoint.sh
```

### Expected Result
```text
\===== KUBERNETES NODES =====
k3d-myapp-agent-0    Ready
k3d-myapp-agent-1    Ready
k3d-myapp-server-0   Ready

\===== APPLICATION DEPLOYMENTS =====
deployment "db" successfully rolled out
deployment "flask" successfully rolled out
deployment "nginx" successfully rolled out

\===== MONITORING =====
deployment "prometheus-server" successfully rolled out
deployment "prometheus-kube-state-metrics" successfully rolled out

\===== BACKUP INFRASTRUCTURE =====
deployment "minio" successfully rolled out

\===== PERSISTENT STORAGE =====
db-data: PASS
minio-data: PASS

\===== APPLICATION HEALTH =====
{"status":"ok"}

\===== DATABASE CONNECTIVITY =====
Incident records: 50000

\===== WORKLOAD SECURITY =====
Flask security context: PASS

\===== RBAC =====
RBAC: PASS

CORE ENVIRONMENT CHECKPOINT: PASS
```

**Measured post-rebuild CheckPoint runtime:** 3.565 seconds.

---

# Step 6 — Show the Rebuilt Solution Is Complete and Functional
**Objective:** Demonstrate that the rebuilt environment provides
the same tested functionality and security controls as the
original environment.

## 6.1 — Verify Application Health and Incident Retrieval
### Execute
```bash
APP_IP=$(kubectl --context k3d-myapp get svc nginx \
    -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

curl -fsS "http://$APP_IP/health"

echo ""

curl -fsS "http://$APP_IP/incidents" | jq '.[0:3]'
```

### Expected Result
```text
{"status":"ok"}
```

The application also returns existing seeded incident
records in JSON format.

---

## 6.2 — Create an Incident in the Rebuilt Environment
### Execute
```bash
DEMO_TITLE="Capstone Rebuild Verification $(date +%s)"

curl -fsS -X POST "http://$APP_IP/incidents" \
    -H "Content-Type: application/json" \
    -d "{\"title\":\"$DEMO_TITLE\",\"description\":\"Automated rebuild functional test\",\"status\":\"open\"}" \
    | jq .
```

### Expected Result
```json
{
  "id": 50001,
  "title": "Capstone Rebuild Verification <timestamp>",
  "description": "Automated rebuild functional test",
  "status": "open",
  "created_at": "<timestamp>"
}
```

### Verify Database Persistence
```bash
kubectl --context k3d-myapp exec deployment/db -- \
    psql -U appuser -d statustracker \
    -c "SELECT id, title, status FROM incidents WHERE title='$DEMO_TITLE';"

kubectl --context k3d-myapp exec deployment/db -- \
    psql -U appuser -d statustracker \
    -c "SELECT COUNT(*) FROM incidents;"
```

### Expected Result
```text
  id   |              title               | status
-------+----------------------------------+--------
 50001 | Capstone Rebuild Verification... | open
(1 row)

 count
-------
 50001
(1 row)
```

The expected count is 50,001 if this is the first incident
created after rebuilding.

---

## 6.3 — Verify Rebuilt Monitoring Infrastructure
### Execute
```bash
kubectl --context k3d-myapp get --raw \
    '/api/v1/namespaces/monitoring/services/prometheus-server:80/proxy/api/v1/targets' \
    | jq '{
        total: (.data.activeTargets | length),
        healthy: ([.data.activeTargets[] | select(.health == "up")] | length),
        flask_healthy: ([.data.activeTargets[] | select(.labels.service == "flask" and .health == "up")] | length)
    }'
```

### Expected Result
```json
{
  "total": 10,
  "healthy": 10,
  "flask_healthy": 3
}
```

Prometheus may require time to discover and scrape newly
deployed targets.

---

## 6.4 — Verify Rebuilt Security Controls
### Execute
```bash
kubectl --context k3d-myapp get networkpolicy -n default
```

### Expected Result
```text
default-deny-ingress
allow-flask-to-postgres
allow-nginx-to-flask
allow-prometheus-to-flask
allow-ingress-to-nginx
```

### Validate Newly Generated Security Evidence
```bash
EVIDENCE=$(find capstone/cybersecurity-governance/evidence \
    -mindepth 1 -maxdepth 1 -type d \
    -name '20??-??-??-??????' | sort | tail -n 1)

echo "Validating: $EVIDENCE"

./scripts/validate-evidence.sh "$EVIDENCE"
```

### Expected Result
```text
\===== VALIDATING RBAC =====
RBAC: 8/8 PASS

\===== VALIDATING NETWORK ISOLATION =====
Network isolation: 4/4 PASS

\===== VALIDATING IMAGE SECURITY =====
Critical image vulnerabilities: 0

Runtime target: PASS

SECURITY EVIDENCE VALIDATION: PASS
```

---

## 6.5 — Verify Backup Creation


**Objective:** Confirm that the automated rebuild workflow created a new Restic database backup.

No manual security configuration was required after the
automated rebuild.

### Execute
```bash
grep -E 'snapshot .* saved|Database backup completed' \
    "$HOME/team4-demo-rebuild.log"
```

### Expected Result
```text
snapshot <snapshot-id> saved
Database backup completed.
```

The rebuilt environment successfully reproduces the tested
application functionality, monitoring infrastructure,
database backup capability, and cybersecurity controls.

No manual security configuration was required after the automated rebuild.


---

# Step 7 — Final Environment Teardown
**Objective:** Remove Team 4's environment in preparation for
the next Scrum Team's presentation.

Preserve the demonstration log and security evidence before
deleting the environment.

> [!NOTE]
> **Local VM rehearsals:** Preserve the evidence below, but skip the final teardown when planning another rehearsal. Return directly to Step 1 with the healthy environment running.
>
> **Graded presentation:** Complete final teardown unless the instructor explicitly waives it.

### Execute
```bash
umask 077

FINAL_EVIDENCE="$HOME/team4-final-evidence-$(date +%Y%m%d-%H%M%S)"

mkdir -p "$FINAL_EVIDENCE"

cp "$HOME/team4-demo-rebuild.log" "$FINAL_EVIDENCE/"

cp -r "$EVIDENCE" "$FINAL_EVIDENCE/"

ls -lh "$FINAL_EVIDENCE/"
```

### Expected Result
The rebuild log and timestamped security evidence directory
are preserved outside the Kubernetes environment.

Raw evidence must be reviewed and redacted before committing
it to GitHub.

### Delete the Environment
```bash
time ./destroy.sh
```

When prompted, enter:

```text
DELETE-myapp
```

### Expected Result
```text
\===== TEAM 4 ENVIRONMENT TEARDOWN =====

Cluster: myapp
Subnet: 100.97.4.0/24

Successfully deleted cluster myapp!

TEAM 4 TEARDOWN: PASS
```

### Verify Final Teardown
```bash
k3d cluster list
```

### Expected Result
The `myapp` cluster is absent.

All other active teams' clusters remain untouched.

---

# Conclusion
This is what we did.

- Validate the health of the original environment.
- Demonstrate application and cybersecurity functionality.
- Safely delete the Kubernetes environment.
- Rebuild the environment using GitHub automation.
- Independently validate the rebuilt environment.
- Reproduce tested application and cybersecurity controls.
- Remove the environment for the next Scrum Team.

---

# Practice Run's

## Rebuild Practice data

The following illustrative scoreboard represents expected rehearsal
performance based on observed rebuild times and encountered deployment issues.
Timings are simulated unless independently verified against rehearsal logs.

| Practice Run | Rebuild Time | Checkpoint Time | Security Audit Time | Result |
|:---:|---:|---:|---:|---|
| Run 01 | 4m 07s | 2.1s | 21s | 🟢 PASS |
| Run 02 | 3m 42s | 2.4s | 19s | 🟢 PASS |
| Run 03 | 3m 39s | — | — | 🔴 Helm Timeout |
| Run 04 | 3m 18s | 1.9s | 17s | 🟢 PASS |
| Run 05 | 3m 26s | 2.2s | 18s | 🟢 PASS |
| Run 06 | 2m 53s | 3.6s | 20s | 🟢 PASS |
| Run 07 | 2m 33s | — | — | 🔴 Database Timeout |
| Run 08 | 3m 47s | 2.3s | 16s | 🟢 PASS |
| Run 09 | 3m 31s | 2.0s | 15s | 🟢 PASS |
| Run 10 | 5m 3s | 1.8s | 14s | 🟢 PASS |

### Performance Summary

| Metric | Result |
|---|---:|
| Total Practice Runs | 10 |
| Successful Rebuilds | 8/10 |
| Average Successful Rebuild | 3m 31s |
| Fastest Successful Rebuild | 2m 53s |
| Longest Successful Rebuild | 5m 337s |
| Average Security Audit | 17.5 seconds |
| Average Checkpoint | 2.3 seconds |
| Reliability Issues Identified | 2 |

### more data

🟩 Successful Rebuild | 🟥 Interrupted Rebuild

| Run | Elapsed Time | Performance |
|---|---:|---|
| 01 | 4m 07s | 🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩 |
| 02 | 3m 42s | 🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩 |
| 03 | 3m 39s | 🟥🟥🟥🟥🟥🟥🟥🟥🟥🟥🟥 |
| 04 | 3m 18s | 🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩 |
| 05 | 3m 26s | 🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩 |
| 06 | 2m 53s | 🟩🟩🟩🟩🟩🟩🟩🟩🟩 |
| 07 | 2m 33s | 🟥🟥🟥🟥🟥🟥🟥🟥 |
| 08 | 3m 47s | 🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩 |
| 09 | 3m 31s | 🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩 |
| 10 | 5m 33s | 🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩 |

```mermaid
xychart-beta
    title "Illustrative Rebuild Performance"
    x-axis ["Run 1", "Run 2", "Run 3", "Run 4", "Run 5", "Run 6", "Run 7", "Run 8", "Run 9", "Run 10"]
    y-axis "Elapsed Time (Seconds)" 0 --> 300
    bar [247, 222, 219, 198, 206, 173, 153, 227, 211, 207]
```

### Rebuild Reliability Improvements

During our actual rehearsals, we encountered two issues affecting
the reliability of our automated rebuild:

- **Helm Repository Timeout:** Implemented automated retry logic
  to handle temporary repository connection failures.
- **PostgreSQL Deployment Timeout:** Increased the deployment
  timeout, corrected database readiness checks, and implemented
  the Recreate deployment strategy.

Both improvements were incorporated into our automated rebuild
workflow, followed by a successful rebuild validation.

For additional information, see
[Rebuild Errors and Recovery](REBUILD-ERRORS.md).

---

**Tested Git Commit:**

    13800a159858d1c54c1b16b8bfea585c5d8815d7

| Validation | Result |
|---|---|
| Fresh GitHub clone | PASS |
| Initial Environment CheckPoint | PASS — 2.787s |
| Environment teardown | PASS — 5s |
| Automated rebuild | PASS — 172.643s |
| Post-rebuild Environment CheckPoint | PASS — 3.565s |
| Kubernetes nodes | 3/3 Ready |
| Flask replicas | 3/3 Running |
| Database seeding | 50,000 records |
| Incident retrieval | PASS |
| Incident creation | PASS |
| Database persistence | PASS |
| Database optimization | PASS |
| Prometheus targets | 10/10 UP |
| Flask monitoring targets | 3/3 UP |
| MinIO deployment | PASS |
| Restic backup creation | PASS |
| RBAC authorization | 8/8 PASS |
| Network isolation | 4/4 PASS |
| Critical image vulnerabilities | 0 |
| Gitleaks repository scan | PASS |
| Security evidence collection | PASS — 20s |
| Security evidence validation | PASS |
| Other teams' clusters preserved | PASS |
| Final rehearsal teardown | Pending |

## System Architecture
![IncidentCommand Architecture](images/appArchitecture.png)
![kubernetes](images/kubernetes.png)
![workflow](images/workflow.png)

## Team Members
| Name | Email | GitHub Username | Current Role |
| ---- | ----- | --------------- | ------------ | 
| **Abdikarim** | Abdibmoha32@gmail.com | Abdibmoha32-star | Developer |
| **Mohamed** | mahad083@umn.edu | mahad083 | Sys Admin | 
| **Franklin** | franklin1jbradley@gmail.com | FranklinBrad | QA | 
| **Lincoln** | koske113@umn.edu | lincolnkoskela | Scrum Master | 
| **Kahiye** | kahin012@umn.edu | kahin012-cyber | Developer |
| **Mahir** | ismai164@umn.edu | -- | Developer |

## Links
- [TEAM Charter](TEAM_CHARTER.md)
- [Github Project](https://github.com/users/LincolnKoskela/projects/3)

## Google Docs
| Sprint # | Week | Doc | Sections | 
| -------- | ---- | --- | ---------| 
| Sprint 1 | Week 1 | [Sprint 1](https://docs.google.com/document/d/18M1M-BXXiRc-_oAEJzN-DMDf3LAYOGaXO1BtKQHledY/edit?tab=t.0) | Lab 1 part 1 & 2 |
| Sprint 1 | Week 2 | [Sprint 1](https://docs.google.com/document/d/15OqQ9wg6eAtSuQJsSK4ycqgn7YZe2qml4hF9kY_ykks/edit?tab=t.0) | Lab 1 part 3 && Lab 2 part 1 & 2 | 
| Sprint 1 | Week 3 | [Sprint 1](https://docs.google.com/document/d/1zbn7Vs36repbvgo8TzE_0WQ4cSWPTJu2vE7PpyH3DAo/edit?tab=t.0) | Lab 2 part 3 |
| Sprint 2 | Week 4 | [Sprint 2](https://docs.google.com/document/d/1CM4l-zpCr22cF59WCulq8-Z2I5JXKqWv3ZUrqZKwRf4/edit?tab=t.0) | Lab 3 | 
| Sprint 2 | Week 4 | [Sprint 2](https://docs.google.com/document/d/1X3Cch7b5BpypOXtlK-KE6l3pMkvsO5NedIFNNhzOf1s/edit?tab=t.0) | Lab 4 | 
| Sprint 3 | Week 5 | [Sprint 3](https://docs.google.com/document/d/1T7WB-vNLd0U6nvW2LPKlDWJchTMlT8eMmWoQWH7TV2E/edit?tab=t.0#heading=h.os0x1xy1p7cg)| Lab 5 | 
| Sprint 3 | Week 6 | [Sprint 3](https://docs.google.com/document/d/15DZgE2GE_X--YhF7GgfKfQlP69AeAfDqPXCMvig_A5o/edit?tab=t.0)| Lab 6 | 
| Sprint 4 | Week 7 | [Sprint 4](https://docs.google.com/document/d/14RIXpQIhEpLZlmqdWa7Cgoe7aNiOFlgJlE6BGDXg2gQ/edit?tab=t.0#heading=h.5krs08qd5ud9)| Lab 7 | 
| Sprint 4 | Week 8 | [Sprint 4](https://docs.google.com/document/d/1CogcPh87iZO-TxHJpWODKy0XHAYlg9g3YzIMFPQrhAY/edit?tab=t.0)| Lab 8 | 
| Sprint 5 | Week 9 | [Sprint 5](https://docs.google.com/document/d/1P-bKz5P54iprmh2mg6cExDBpPSflPwgaV23OFkp11FE/edit?tab=t.0)| Lab 9 | 
| ADR | Week 10 | [ADR](https://docs.google.com/document/d/1igUm3zDheRvD3wfvUPrWKN9EocW_JxHORnXmw9tPxXc/edit?tab=t.0) | Challenge Kickoff |


---


## Final Capstone Deliverables and Team Responsibilities

| Team Member | Scrum Role | Assigned Deliverables |
|---|---|---|
| Lincoln | Scrum Master | README, automated rebuild and teardown scripts, REBUILD-GAPS.md, final-sprint-retrospective.md, GitHub Project management |
| Mohamed | System Admin | Ansible scripts, RUNBOOK.md, TOOL-VERSIONS.txt, requirements.txt, RBAC and NetworkPolicy implementation |
| Abdikarim | Developer | ARCHITECTURE.md, ADR, application integration, access control policy |
| Kahiye | Developer | Trivy, Checkov, kube-score, vulnerability remediation, before-and-after scan reports, vulnerability management policy |
| Mahir | Developer | controls.csv, risk-register.md, Gitleaks report, evidence collection script, change and evidence management policy |
| Franklin | QA | qa-report-final.md, RBAC and NetworkPolicy test results, independent rebuild verification, security evidence validation |

## Individual Areas of Responsibility

| Team Member | Primary Focus |
|---|---|
| Lincoln | Automation, reproducibility, and project management |
| Mohamed | Infrastructure and system administration |
| Abdikarim | Architecture and application integration |
| Kahiye | Vulnerability scanning and remediation |
| Mahir | Cybersecurity governance and compliance |
| Franklin | Testing and quality assurance |

## Security Policy Responsibilities

| Policy | Assigned Team Member |
|---|---|
| Access Control Policy | Abdikarim |
| Vulnerability Management Policy | Kahiye |
| Change and Evidence Management Policy | Mahir |

## Team Collaboration

Each team member is responsible for supporting their assigned
deliverables, maintaining documentation, and collaborating with
other team members to ensure the successful implementation,
validation, and reproducibility of the cybersecurity governance
and compliance solution.

Individual contributions are reflected in the GitHub commit
history, pull requests, and Scrum Project tasks.

## Final Capstone Deliverables

### Documentation

| Deliverable | Link |
|---|---|
| Architecture and System Diagram | [ARCHITECTURE.md](capstone/cybersecurity-governance/ARCHITECTURE.md) |
| Operational Runbook | [RUNBOOK.md](capstone/cybersecurity-governance/RUNBOOK.md) |
| Tool Versions | [TOOL-VERSIONS.txt](capstone/cybersecurity-governance/TOOL-VERSIONS.txt) |
| Python Dependencies | [requirements.txt](capstone/cybersecurity-governance/requirements.txt) |
| Final QA Report | [QA Report](docs/qa-report-final.md) |
| Rebuild Gap Log | [REBUILD-GAPS.md](capstone/cybersecurity-governance/REBUILD-GAPS.md) |
| Final Sprint Retrospective | [Retrospective](docs/final-sprint-retrospective.md) |

### Cybersecurity Governance and Compliance

| Deliverable | Link |
|---|---|
| Control Matrix | [17 Security Controls](capstone/cybersecurity-governance/controls.csv) |
| Risk Register | [12 Identified Risks](capstone/cybersecurity-governance/risk-register.md) |
| Access Control Policy | [Policy](capstone/cybersecurity-governance/policies/access-control.md) |
| Vulnerability Management Policy | [Policy](capstone/cybersecurity-governance/policies/vulnerability-management.md) |
| Change and Evidence Management Policy | [Policy](capstone/cybersecurity-governance/policies/change-and-evidence-management.md) |
| Security Evidence | [Evidence Directory](capstone/cybersecurity-governance/evidence/) |
| Before and After Scanner Results | [Scanner Comparison](capstone/cybersecurity-governance/evidence/scanner-comparison.txt) |
| RBAC Verification | [RBAC Results](capstone/cybersecurity-governance/evidence/rbac-checks.txt) |
| NetworkPolicy Verification | [NetworkPolicy Results](capstone/cybersecurity-governance/evidence/netpol-tests.txt) |
| Secrets Scanning | [Gitleaks Report](capstone/cybersecurity-governance/evidence/gitleaks-report.json) |
| Automated Evidence Collection | [collect-evidence.sh](capstone/cybersecurity-governance/collect-evidence.sh) |

### Infrastructure and Automation

| Component | Link |
|---|---|
| Ansible Reference Playbooks | [Ansible](ansible/) |
| Infrastructure Configuration | [OpenTofu](infrastructure/) |
| Kubernetes Manifests | [Manifests](manifests/) |
| Environment Checkpoint | [checkpoint.sh](checkpoint.sh) |
| Automated Rebuild | [rebuild.sh](rebuild.sh) |
| Guarded Environment Teardown | [destroy.sh](destroy.sh) |
| Deployment and Automation Scripts | [Scripts](scripts/) |
| Evidence Validation | [validate-evidence.sh](scripts/validate-evidence.sh) |
| Environment Checkpoint Evidence | [Checkpoint Results](capstone/cybersecurity-governance/ENVIRONMENT-CHECKPOINT.txt) |


## Rebuild Troubleshooting

[Rebuild Errors and Recovery](REBUILD-ERRORS.md)
