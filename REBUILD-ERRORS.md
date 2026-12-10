# Rebuild Errors and Recovery

This document provides immediate recovery commands and additional
troubleshooting procedures for issues encountered during rebuild rehearsals.

If the automated rebuild fails, remain in the current rebuild repository.
Do not destroy the cluster or restart the entire rebuild unnecessarily.

## Quick Navigation

- [Quick Recovery — Helm Timeout](#1-quick-recovery--helm-timeout)
- [Quick Recovery — PostgreSQL Timeout](#2-quick-recovery--postgresql-timeout)
- [Detailed Troubleshooting — Helm](#3-detailed-troubleshooting--helm)
- [Detailed Troubleshooting — PostgreSQL](#4-detailed-troubleshooting--postgresql)
- [Validation Results](#5-validation-results)

---

# 1. Quick Recovery — Helm Timeout

**Problem:** Helm timed out connecting to the Prometheus repository,
interrupting the automated rebuild during monitoring deployment.

**Solution:** Implemented three automated repository connection attempts.

**Commit:** `b9ce312` — Add retry logic for Helm repository connection.

## Immediate Recovery

If the rebuild fails during monitoring deployment due to a Helm
connection timeout, copy and paste the entire block below.

This retries monitoring deployment and completes the remaining
rebuild stages.

```bash
(
    set -Eeuo pipefail
    umask 077

    export TEAM_REPO_REMOTE="git@github.com:LincolnKoskela/INET-4031-LAB-01.git"

    if [ -x "$HOME/cybersecurity-governance-venv/bin/checkov" ]; then
        export CHECKOV="$HOME/cybersecurity-governance-venv/bin/checkov"
        export PATH="$HOME/cybersecurity-governance-venv/bin:$PATH"
    fi

    echo "=== Resuming Monitoring Deployment ==="
    ./scripts/deploy-monitoring.sh

    echo "=== Deploying Backup Infrastructure ==="
    ./scripts/deploy-backup.sh
    ./scripts/backup-database.sh

    echo "=== Verifying Application ==="
    APP_IP=$(kubectl --context k3d-myapp get svc nginx \
        -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

    curl -fsS "http://$APP_IP/health"
    echo

    echo "=== Collecting Security Evidence ==="
    AUDIT_LOG=$(mktemp)

    ./capstone/cybersecurity-governance/collect-evidence.sh \
        | tee "$AUDIT_LOG"

    EVIDENCE=$(sed -n 's/^Evidence directory:[[:space:]]*//p' \
        "$AUDIT_LOG" | tail -n 1)

    test -n "$EVIDENCE"
    test -d "$EVIDENCE"

    ./scripts/validate-evidence.sh "$EVIDENCE"

    echo "=== Running Environment Checkpoint ==="
    ./checkpoint.sh

    echo "=== REBUILD RECOVERY COMPLETE ==="
)
```

### Expected Result

- Monitoring successfully deployed.
- Database backup created.
- Application health check passed.
- Security evidence validation passed.
- Environment checkpoint passed.

This recovery approach previously succeeded during team practice.

If recovery fails, proceed to Section 3.

---

# 2. Quick Recovery — PostgreSQL Timeout

**Problem:** Persistent storage provisioning and PostgreSQL image
downloads exceeded the original 120-second deployment timeout.

Additional investigation identified an incorrect database health
probe and a potential storage conflict during rolling updates.

**Solution:**

- Increased the database deployment timeout to 240 seconds.
- Corrected the database health probe to reference `statustracker`.
- Changed the database deployment strategy to `Recreate`.

**Commit:** `a510370` — Improve PostgreSQL deployment reliability.

## Immediate Recovery

Use this procedure only if the rebuild failed during the database
rollout, before Flask deployment.

The following commands wait for PostgreSQL to become available,
verify the database deployment strategy, and resume the remaining
rebuild stages.

Do not execute this procedure if database logs indicate storage
corruption or multiple instances accessing the same volume.

```bash
(
    set -Eeuo pipefail
    umask 077

    export TEAM_REPO_REMOTE="git@github.com:LincolnKoskela/INET-4031-LAB-01.git"

    if [ -x "$HOME/cybersecurity-governance-venv/bin/checkov" ]; then
        export CHECKOV="$HOME/cybersecurity-governance-venv/bin/checkov"
        export PATH="$HOME/cybersecurity-governance-venv/bin:$PATH"
    fi

    echo "=== Checking Database Deployment ==="

    kubectl --context k3d-myapp get pods -l app=db
    kubectl --context k3d-myapp get pvc

    STRATEGY=$(kubectl --context k3d-myapp get deployment db \
        -o jsonpath='{.spec.strategy.type}')

    if [ "$STRATEGY" != "Recreate" ]; then
        echo "Unexpected database deployment strategy. Stopping."
        exit 1
    fi

    echo "=== Waiting for PostgreSQL ==="

    kubectl --context k3d-myapp \
        rollout status deployment/db --timeout=240s

    kubectl --context k3d-myapp exec deployment/db -- \
        pg_isready -U appuser -d statustracker

    echo "=== Verifying Database Connectivity ==="

    kubectl --context k3d-myapp exec deployment/db -- \
        psql -U appuser -d statustracker \
        -v ON_ERROR_STOP=1 -c 'SELECT 1;'

    echo "=== Resuming Application Deployment ==="

    ./scripts/deploy-app.sh

    echo "=== Checking Database Records ==="

    ROWS=$(kubectl --context k3d-myapp exec deployment/db -- \
        psql -U appuser -d statustracker \
        -v ON_ERROR_STOP=1 \
        -tAc 'SELECT COUNT(*) FROM incidents;')

    if [[ ! "$ROWS" =~ ^[0-9]+$ ]]; then
        echo "Invalid database record count. Stopping."
        exit 1
    fi

    if [ "$ROWS" -eq 0 ]; then
        echo "=== Seeding Database ==="

        kubectl --context k3d-myapp exec deployment/flask -- \
            python3 /app/seed.py --rows 50000

    elif [ "$ROWS" -lt 50000 ]; then
        echo "Partial dataset detected. Investigate before reseeding."
        exit 1
    else
        echo "Database already contains sufficient records."
    fi

    echo "=== Optimizing Database ==="
    ./scripts/optimize-database.sh

    echo "=== Deploying Monitoring ==="
    ./scripts/deploy-monitoring.sh

    echo "=== Deploying Backup Infrastructure ==="
    ./scripts/deploy-backup.sh
    ./scripts/backup-database.sh

    echo "=== Verifying Application ==="

    APP_IP=$(kubectl --context k3d-myapp get svc nginx \
        -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

    curl -fsS "http://$APP_IP/health"
    echo

    echo "=== Collecting Security Evidence ==="

    AUDIT_LOG=$(mktemp)

    ./capstone/cybersecurity-governance/collect-evidence.sh \
        | tee "$AUDIT_LOG"

    EVIDENCE=$(sed -n 's/^Evidence directory:[[:space:]]*//p' \
        "$AUDIT_LOG" | tail -n 1)

    test -n "$EVIDENCE"
    test -d "$EVIDENCE"

    ./scripts/validate-evidence.sh "$EVIDENCE"

    echo "=== Running Environment Checkpoint ==="
    ./checkpoint.sh

    echo "=== REBUILD RECOVERY COMPLETE ==="
)
```

### Expected Result

- PostgreSQL successfully deployed.
- Flask and Nginx successfully deployed.
- At least 50,000 incident records available.
- Monitoring successfully deployed.
- Database backup created.
- Security evidence validation passed.
- Environment checkpoint passed.

If monitoring fails during this recovery, use the Helm recovery
procedure in Section 1.

If PostgreSQL remains unhealthy, proceed to Section 4.

---

# 3. Detailed Troubleshooting — Helm

Use these procedures only if the immediate recovery fails.

## Step 1 — Check Repository Connectivity

```bash
getent hosts prometheus-community.github.io

curl -I --connect-timeout 10 --max-time 30 \
    https://prometheus-community.github.io/helm-charts/index.yaml
```

Expected: Successful DNS resolution and HTTP 200.

If connectivity fails, retry the repository download:

```bash
curl -fsSL \
    --retry 3 \
    --retry-delay 5 \
    --connect-timeout 10 \
    --max-time 60 \
    https://prometheus-community.github.io/helm-charts/index.yaml \
    -o /dev/null
```

If connectivity is restored, proceed to Step 2.

## Step 2 — Refresh Helm Repository

```bash
helm repo add prometheus-community \
    https://prometheus-community.github.io/helm-charts \
    --force-update

helm repo update prometheus-community

helm search repo prometheus-community/prometheus \
    --version 29.35.0
```

Verify that the required chart can be retrieved:

```bash
helm show chart prometheus-community/prometheus \
    --version 29.35.0
```

If successful, rerun the immediate Helm recovery block in Section 1.

## Step 3 — Inspect Monitoring Deployment

If Helm can access the repository but monitoring fails to deploy:

```bash
helm list --kube-context k3d-myapp \
    -n monitoring --all

kubectl --context k3d-myapp get pods -n monitoring

kubectl --context k3d-myapp get deployments -n monitoring

kubectl --context k3d-myapp get events -n monitoring \
    --sort-by='.lastTimestamp' | tail -30
```

Inspect container logs:

```bash
kubectl --context k3d-myapp \
    logs deployment/prometheus-server \
    -n monitoring --all-containers=true --tail=50
```

## Step 4 — Allow Additional Deployment Time

If monitoring pods are still initializing:

```bash
kubectl --context k3d-myapp \
    rollout status deployment/prometheus-server \
    -n monitoring --timeout=180s

kubectl --context k3d-myapp \
    rollout status deployment/prometheus-kube-state-metrics \
    -n monitoring --timeout=180s
```

## Step 5 — Verify Monitoring Functionality

```bash
kubectl --context k3d-myapp get --raw \
    '/api/v1/namespaces/monitoring/services/prometheus-server:80/proxy/api/v1/targets' \
    | jq '{
        total: (.data.activeTargets | length),
        healthy: ([.data.activeTargets[] |
            select(.health == "up")] | length),
        flask_healthy: ([.data.activeTargets[] |
            select(.labels.service == "flask" and
                   .health == "up")] | length)
    }'
```

Expected rehearsal result:

```json
{
    "total": 10,
    "healthy": 10,
    "flask_healthy": 3
}
```

Allow additional time for Prometheus to discover and scrape targets.

If monitoring is healthy, use the remaining backup and evidence
commands from Section 1.

---

# 4. Detailed Troubleshooting — PostgreSQL

Use these procedures only if the immediate recovery fails.

## Step 1 — Identify the Database Failure

```bash
kubectl --context k3d-myapp get pods -l app=db -o wide

kubectl --context k3d-myapp get pvc

kubectl --context k3d-myapp describe pods -l app=db

kubectl --context k3d-myapp get events \
    --sort-by='.lastTimestamp' | tail -30
```

| Condition | Potential Cause |
|---|---|
| Pending | Storage provisioning or scheduling delay |
| ContainerCreating | Image download or volume mounting |
| ImagePullBackOff | Image registry connection failure |
| CrashLoopBackOff | Database startup or storage failure |
| Running but not Ready | Database initialization or probe failure |

## Step 2 — Check Persistent Storage

```bash
kubectl --context k3d-myapp get pvc

kubectl --context k3d-myapp describe pvc

kubectl --context k3d-myapp get storageclass

kubectl --context k3d-myapp \
    logs deployment/local-path-provisioner \
    -n kube-system --tail=50
```

Expected: Database persistent volume claim is `Bound`.

If storage provisioning is progressing normally, allow
additional deployment time:

```bash
kubectl --context k3d-myapp \
    rollout status deployment/db --timeout=240s
```

Do not delete the persistent volume claim.

## Step 3 — Recover Failed Image Downloads

If the database reports `ImagePullBackOff` or `ErrImagePull`,
verify registry connectivity:

```bash
curl -I --connect-timeout 10 --max-time 30 \
    https://registry-1.docker.io/v2/
```

An HTTP 401 response is normal for an unauthenticated request.

Download and import the configured database image into
Team 4's cluster:

```bash
(
    set -Eeuo pipefail

    DB_IMAGE=$(kubectl --context k3d-myapp get deployment db \
        -o jsonpath='{.spec.template.spec.containers[0].image}')

    test -n "$DB_IMAGE"

    echo "Downloading: $DB_IMAGE"

    docker pull "$DB_IMAGE"

    k3d image import "$DB_IMAGE" -c myapp

    kubectl --context k3d-myapp \
        rollout status deployment/db --timeout=240s
)
```

If the database becomes ready, rerun the immediate PostgreSQL
recovery block in Section 2.

## Step 4 — Inspect Database Logs

```bash
kubectl --context k3d-myapp \
    logs deployment/db --tail=60
```

If the container has restarted:

```bash
kubectl --context k3d-myapp \
    logs deployment/db --previous --tail=60
```

| Log Message | Potential Meaning |
|---|---|
| ready to accept connections | Database is operational |
| database "appuser" does not exist | Incorrect probe or database reference |
| database system is starting up | Initialization in progress |
| password authentication failed | Credential mismatch |
| postmaster.pid errors | Potential database process or storage conflict |
| No space left on device | Insufficient disk space |

Do not manually remove PostgreSQL lock files.

## Step 5 — Verify Database Configuration

```bash
kubectl --context k3d-myapp get deployment db \
    -o jsonpath='{.spec.strategy.type}'

echo

grep -n 'pg_isready' manifests/db-deployment.yaml

kubectl --context k3d-myapp get pods -l app=db -o wide
```

Expected deployment strategy:

```text
Recreate
```

Expected database probe:

```bash
pg_isready -U appuser -d statustracker
```

Only one active PostgreSQL instance should access the database volume.

If the deployment strategy is incorrect or multiple database
instances are accessing the same volume, stop and investigate.

## Step 6 — Verify Database Connectivity

```bash
kubectl --context k3d-myapp exec deployment/db -- \
    pg_isready -U appuser -d statustracker

kubectl --context k3d-myapp exec deployment/db -- \
    psql -U appuser -d statustracker \
    -v ON_ERROR_STOP=1 -c 'SELECT 1;'
```

Expected:

```text
accepting connections
```

If both commands succeed and Flask has not yet been deployed,
rerun the immediate PostgreSQL recovery block in Section 2.

## Step 7 — Check Available Resources

If deployment continues to fail:

```bash
free -h

df -h /

docker stats --no-stream

kubectl --context k3d-myapp get nodes
```

Look for insufficient memory, disk space, or unavailable nodes.

Do not prune Docker resources or restart shared infrastructure.

---

# 5. Validation Results

Following the reliability improvements, the automated rebuild
completed successfully in 207 seconds.

| Validation | Result |
|---|---|
| Automated rebuild | 3m 27s |
| Running pods | 14/14 |
| Container restarts | 0 |
| Environment checkpoint | PASS |
| RBAC | 8/8 PASS |
| Network isolation | 4/4 PASS |
| Critical image vulnerabilities | 0 |
| Security evidence validation | PASS |

## Final Verification

After recovering from either issue:

```bash
time ./checkpoint.sh

kubectl --context k3d-myapp get pods -A

kubectl --context k3d-myapp get pvc -A
```

If the checkpoint passes, return to Step 5 of the main
demonstration README.

---

## Recovery Limitations and Safety

- The Helm recovery approach previously succeeded during rehearsal.
- The database recovery procedure with the latest fixes has not
  been independently tested.
- Additional debugging procedures are contingency measures.
- Commands assume the latest repository and installed prerequisites.
- If evidence directory extraction fails, inspect the audit output
  and validate only the newly generated evidence directory.
- Never delete persistent storage to resolve a deployment timeout.
- Never expose credentials or disable security controls.
- Never modify another team's environment.
- A manually resumed rebuild must be reported as a recovery,
  rather than an uninterrupted automated rebuild.

---

[Return to Main README](README.md)