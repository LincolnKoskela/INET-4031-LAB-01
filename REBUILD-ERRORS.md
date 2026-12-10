# Rebuild Errors and Recovery

This document provides troubleshooting and recovery procedures for
deployment issues encountered during automated rebuild rehearsals.

The objective is to identify the cause of a failure, recover the
affected component, and resume the rebuild without unnecessarily
destroying the environment.

---

## Initial Troubleshooting

If the automated rebuild fails, do not immediately rerun `rebuild.sh`
or destroy the environment.

Remain in the current rebuild repository.

### Step 1 — Identify the Failed Stage

```bash
tail -n 60 "$HOME/team4-demo-rebuild.log"
```

Search for common errors:

```bash
grep -inE 'error|failed|timeout|deadline|fatal' \
    "$HOME/team4-demo-rebuild.log" | tail -20
```

### Step 2 — Verify the Environment

```bash
pwd

git rev-parse --short HEAD

k3d cluster list

kubectl --context k3d-myapp get nodes

kubectl --context k3d-myapp get pods -A

kubectl --context k3d-myapp get deployments -A
```

Expected:

- The current directory is the fresh rebuild repository.
- The `myapp` cluster exists.
- Kubernetes nodes are Ready.
- Previously deployed components remain operational.

### Step 3 — Check Available Resources

```bash
free -h

df -h /

docker stats --no-stream

kubectl --context k3d-myapp get events -A \
    --sort-by='.lastTimestamp' | tail -30
```

Look for:

- Insufficient memory.
- Insufficient disk space.
- Failed scheduling.
- Failed image downloads.
- Persistent storage provisioning errors.
- Container restarts.

> **Safety:** Only operate on Team 4's `myapp` cluster.
> Do not restart shared services, prune Docker resources, delete
> persistent storage, or modify another team's environment.

---

# 1. Helm Repository Connection Timeout

## Problem

During a rehearsal, Helm timed out connecting to the Prometheus
repository, stopping the automated rebuild during monitoring deployment.

Example error:

```text
context deadline exceeded
```

## Implemented Solution

Added retry logic to attempt the repository connection up to three
times before failing.

**Commit:** `b9ce312` — Add retry logic for Helm repository connection.

---

## Troubleshooting Step 1 — Check Monitoring Status

```bash
helm list --kube-context k3d-myapp \
    --namespace monitoring --all

kubectl --context k3d-myapp get pods \
    --namespace monitoring

kubectl --context k3d-myapp get deployments \
    --namespace monitoring
```

If the monitoring namespace does not exist, the failure may have
occurred before monitoring resources were created.

If monitoring resources already exist, inspect their status before
attempting another deployment.

---

## Troubleshooting Step 2 — Verify DNS Resolution

```bash
getent hosts prometheus-community.github.io

getent hosts github.com
```

Expected:

Both hostnames resolve to IP addresses.

If neither hostname resolves, the issue may involve DNS or external
network connectivity rather than Helm itself.

Inspect the current DNS configuration:

```bash
cat /etc/resolv.conf

ip route
```

Do not modify shared DNS or network settings during the demonstration.

---

## Troubleshooting Step 3 — Verify Repository Connectivity

```bash
curl -I --connect-timeout 10 --max-time 30 \
    https://prometheus-community.github.io/helm-charts/index.yaml
```

Expected:

```text
HTTP/2 200
```

An HTTP 200 response confirms that the repository index is reachable.

To verify that the complete repository index can be downloaded:

```bash
curl -fsSL --connect-timeout 10 --max-time 60 \
    https://prometheus-community.github.io/helm-charts/index.yaml \
    -o /dev/null
```

If the download fails, retry the connection:

```bash
curl -fsSL \
    --retry 3 \
    --retry-delay 5 \
    --connect-timeout 10 \
    --max-time 60 \
    https://prometheus-community.github.io/helm-charts/index.yaml \
    -o /dev/null
```

If the connection remains unavailable, stop and investigate the
external connectivity issue.

Do not disable TLS certificate verification.

---

## Troubleshooting Step 4 — Verify Helm Repository Configuration

```bash
helm repo list
```

Register or refresh the Prometheus repository:

```bash
helm repo add prometheus-community \
    https://prometheus-community.github.io/helm-charts \
    --force-update
```

Update the repository index:

```bash
helm repo update prometheus-community
```

Verify that the required chart is available:

```bash
helm search repo prometheus-community/prometheus \
    --version 29.35.0
```

Verify that Helm can retrieve the chart metadata:

```bash
helm show chart prometheus-community/prometheus \
    --version 29.35.0
```

If these commands succeed, retry monitoring deployment.

---

## Troubleshooting Step 5 — Retry Monitoring Deployment

```bash
time ./scripts/deploy-monitoring.sh
```

Verify the deployment:

```bash
kubectl --context k3d-myapp \
    get pods -n monitoring

kubectl --context k3d-myapp \
    get deployments -n monitoring
```

Wait for the monitoring deployments:

```bash
kubectl --context k3d-myapp \
    rollout status deployment/prometheus-server \
    -n monitoring --timeout=180s

kubectl --context k3d-myapp \
    rollout status deployment/prometheus-kube-state-metrics \
    -n monitoring --timeout=180s
```

If both deployments become available, proceed to the remaining
rebuild stages.

---

## Troubleshooting Step 6 — Monitoring Pods Are Not Ready

If Helm successfully installs the chart but the monitoring pods
remain unhealthy, inspect the Kubernetes events:

```bash
kubectl --context k3d-myapp \
    get events -n monitoring \
    --sort-by='.lastTimestamp' | tail -30
```

Inspect the Prometheus pods:

```bash
kubectl --context k3d-myapp \
    describe pods -n monitoring
```

Inspect Prometheus logs:

```bash
kubectl --context k3d-myapp \
    logs deployment/prometheus-server \
    -n monitoring --all-containers=true --tail=50
```

Common conditions:

| Condition | Potential Cause | Action |
|---|---|---|
| Pending | Insufficient resources or scheduling delay | Inspect pod events |
| ImagePullBackOff | Image registry connection failure | Verify registry connectivity |
| ErrImagePull | Image download failure | Inspect image pull events |
| CrashLoopBackOff | Container configuration or startup failure | Inspect container logs |
| Running but not Ready | Initialization or readiness probe delay | Inspect probes and wait for rollout |

If the issue involves an image download, test registry connectivity:

```bash
curl -I --connect-timeout 10 --max-time 30 \
    https://registry-1.docker.io/v2/
```

An HTTP 401 response is normal for an unauthenticated Docker
registry request and confirms that the endpoint is reachable.

After connectivity is restored, Kubernetes should automatically
retry failed image downloads.

Do not repeatedly uninstall and reinstall monitoring while
Kubernetes is still initializing the deployment.

---

## Troubleshooting Step 7 — Verify Monitoring Functionality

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

Prometheus may require additional time to discover and scrape
all targets immediately after deployment.

---

## Resume Rebuild After Monitoring Recovery

Once monitoring is healthy, execute the remaining rebuild stages.

```bash
(
    set -Eeuo pipefail
    umask 077

    export TEAM_REPO_REMOTE="git@github.com:LincolnKoskela/INET-4031-LAB-01.git"

    if [ -x "$HOME/cybersecurity-governance-venv/bin/checkov" ]; then
        export CHECKOV="$HOME/cybersecurity-governance-venv/bin/checkov"
        export PATH="$HOME/cybersecurity-governance-venv/bin:$PATH"
    fi

    ./scripts/deploy-backup.sh
    ./scripts/backup-database.sh

    APP_IP=$(kubectl --context k3d-myapp get svc nginx \
        -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

    test -n "$APP_IP"

    curl -fsS "http://$APP_IP/health"

    AUDIT_LOG=$(mktemp)

    ./capstone/cybersecurity-governance/collect-evidence.sh \
        | tee "$AUDIT_LOG"

    EVIDENCE=$(sed -n 's/^Evidence directory:[[:space:]]*//p' \
        "$AUDIT_LOG" | tail -n 1)

    if [ -z "$EVIDENCE" ] || [ ! -d "$EVIDENCE" ]; then
        echo "Could not identify the newly generated evidence directory."
        echo "Inspect the audit output: $AUDIT_LOG"
        exit 1
    fi

    ./scripts/validate-evidence.sh "$EVIDENCE"

    ./checkpoint.sh
)
```

Expected:

```text
SECURITY EVIDENCE VALIDATION: PASS
```

The environment checkpoint should also pass.

If monitoring fails again or external connectivity cannot be
restored, stop and report the failure.

---

# 2. PostgreSQL Deployment Timeout

## Problem

Persistent storage provisioning and the PostgreSQL image download
exceeded the original 120-second deployment timeout.

During recovery, we also discovered an incorrect database health
probe and a potential storage conflict caused by the rolling
update strategy.

## Implemented Solution

- Increased the database deployment timeout from 120 to 240 seconds.
- Corrected the database health probe to reference `statustracker`.
- Changed the PostgreSQL deployment strategy from `RollingUpdate`
  to `Recreate` to prevent overlapping database instances.

**Commit:** `a510370` — Improve PostgreSQL deployment reliability.

---

## Troubleshooting Step 1 — Inspect Database Status

```bash
kubectl --context k3d-myapp get pods -l app=db -o wide

kubectl --context k3d-myapp get deployment db

kubectl --context k3d-myapp get pvc

kubectl --context k3d-myapp describe pods -l app=db
```

Inspect recent Kubernetes events:

```bash
kubectl --context k3d-myapp get events \
    --sort-by='.lastTimestamp' | tail -30
```

Identify whether the database is:

- Waiting for persistent storage.
- Downloading its container image.
- Initializing PostgreSQL.
- Failing its health probes.
- Experiencing container crashes.

---

## Troubleshooting Step 2 — Verify Persistent Storage

```bash
kubectl --context k3d-myapp get pvc

kubectl --context k3d-myapp describe pvc

kubectl --context k3d-myapp get storageclass

kubectl --context k3d-myapp get pv
```

Expected:

The database persistent volume claim should report:

```text
Bound
```

If the persistent volume claim reports `Pending`, inspect
its events for provisioning or scheduling errors.

Inspect the storage provisioner:

```bash
kubectl --context k3d-myapp \
    get pods -n kube-system
```

```bash
kubectl --context k3d-myapp \
    logs deployment/local-path-provisioner \
    -n kube-system --tail=50
```

If provisioning is progressing normally, allow additional
time for the storage claim to become available.

```bash
kubectl --context k3d-myapp \
    rollout status deployment/db --timeout=240s
```

> **Warning:** Never delete the database PVC as a routine
> troubleshooting step. This may permanently destroy database data.

---

## Troubleshooting Step 3 — Verify PostgreSQL Image Availability

Identify the configured PostgreSQL image:

```bash
kubectl --context k3d-myapp get deployment db \
    -o jsonpath='{.spec.template.spec.containers[*].image}'

echo
```

Inspect image download events:

```bash
kubectl --context k3d-myapp describe pods -l app=db \
    | tail -40
```

If the pod reports `ErrImagePull` or `ImagePullBackOff`,
verify Docker registry connectivity:

```bash
curl -I --connect-timeout 10 --max-time 30 \
    https://registry-1.docker.io/v2/
```

If connectivity is available but Kubernetes continues to
experience image download problems, the configured database
image can be downloaded and imported into Team 4's cluster.

```bash
DB_IMAGE=$(kubectl --context k3d-myapp get deployment db \
    -o jsonpath='{.spec.template.spec.containers[0].image}')

echo "Database image: $DB_IMAGE"
```

```bash
docker pull "$DB_IMAGE" && \
    k3d image import "$DB_IMAGE" -c myapp
```

Wait for the database rollout:

```bash
kubectl --context k3d-myapp \
    rollout status deployment/db --timeout=240s
```

This imports the image into Team 4's cluster without
recreating the environment.

---

## Troubleshooting Step 4 — Inspect PostgreSQL Logs

```bash
kubectl --context k3d-myapp \
    logs deployment/db --tail=60
```

If the database container has restarted:

```bash
kubectl --context k3d-myapp \
    logs deployment/db --previous --tail=60
```

Common log messages:

| Log Message | Potential Meaning |
|---|---|
| database system is ready to accept connections | PostgreSQL is operational |
| database "appuser" does not exist | Incorrect database health probe |
| password authentication failed | Credential mismatch |
| database system is starting up | PostgreSQL initialization is in progress |
| could not open file "postmaster.pid" | Potential storage or database process conflict |
| No space left on device | Insufficient disk space |

Do not manually remove PostgreSQL lock files or database files.

---

## Troubleshooting Step 5 — Verify Deployment Strategy

Confirm that the database uses the corrected deployment strategy:

```bash
kubectl --context k3d-myapp get deployment db \
    -o jsonpath='{.spec.strategy.type}'

echo
```

Expected:

```text
Recreate
```

Inspect the database pods:

```bash
kubectl --context k3d-myapp get pods -l app=db -o wide
```

Only one active PostgreSQL instance should be using the
database's persistent storage.

Verify the repository contains the corrected configuration:

```bash
grep -A 3 'strategy:' manifests/db-deployment.yaml
```

Expected:

```yaml
strategy:
  type: Recreate
```

If the repository configuration is correct but the live
deployment still uses `RollingUpdate`, stop and investigate
why the latest manifest was not applied.

Do not initiate another database rollout while multiple
database instances may be accessing the same persistent volume.

---

## Troubleshooting Step 6 — Verify Database Health Probes

Inspect the configured health probes:

```bash
kubectl --context k3d-myapp get deployment db -o json \
    | jq '.spec.template.spec.containers[] |
        {
            name,
            readinessProbe,
            livenessProbe,
            startupProbe
        }'
```

Verify that the repository references the correct database:

```bash
grep -n 'pg_isready' manifests/db-deployment.yaml
```

The corrected probe should reference:

```bash
pg_isready -U appuser -d statustracker
```

Test PostgreSQL readiness directly:

```bash
kubectl --context k3d-myapp exec deployment/db -- \
    pg_isready -U appuser -d statustracker
```

Expected:

```text
accepting connections
```

Note that `pg_isready` confirms server readiness but does not
fully validate database authentication or application schema.

---

## Troubleshooting Step 7 — Verify Database Credentials

Confirm that the application credentials secret exists:

```bash
kubectl --context k3d-myapp get secret flask-credentials
```

Inspect only the names of the configured secret keys:

```bash
kubectl --context k3d-myapp get secret flask-credentials \
    -o json | jq '.data | keys'
```

Inspect the database deployment's secret references:

```bash
kubectl --context k3d-myapp get deployment db -o json \
    | jq '.spec.template.spec.containers[] |
        {name, envFrom}'
```

Test database authentication using the database container's
configured credentials:

```bash
kubectl --context k3d-myapp exec deployment/db -- \
    sh -c 'PGPASSWORD="$POSTGRES_PASSWORD" \
    psql -h 127.0.0.1 -U appuser -d statustracker \
    -tAc "SELECT 1;"'
```

Expected:

```text
1
```

If authentication fails, investigate the secret configuration
and existing database initialization state.

Do not regenerate credentials against an already initialized
database without a planned credential rotation procedure.

> **Security:** Never print decoded passwords, secret values,
> or database connection strings during the live demonstration.

---

## Troubleshooting Step 8 — Verify Database Readiness

Wait for the database deployment:

```bash
kubectl --context k3d-myapp \
    rollout status deployment/db --timeout=240s
```

Verify the database pod:

```bash
kubectl --context k3d-myapp get pods -l app=db
```

Verify PostgreSQL readiness:

```bash
kubectl --context k3d-myapp exec deployment/db -- \
    pg_isready -U appuser -d statustracker
```

Verify database connectivity:

```bash
kubectl --context k3d-myapp exec deployment/db -- \
    psql -U appuser -d statustracker -c 'SELECT 1;'
```

Expected:

```text
deployment "db" successfully rolled out
```

The database pod should report `Running` and `1/1` Ready.

If these checks succeed, and the original rebuild failure
occurred before Flask deployment, resume application deployment.

---

## Resume Rebuild After Database Recovery

### Step 1 — Resume Application Deployment

```bash
time ./scripts/deploy-app.sh
```

Verify application deployment:

```bash
kubectl --context k3d-myapp get deployments

kubectl --context k3d-myapp get pods

kubectl --context k3d-myapp \
    rollout status deployment/flask --timeout=180s

kubectl --context k3d-myapp \
    rollout status deployment/nginx --timeout=180s
```

Verify the application endpoint:

```bash
APP_IP=$(kubectl --context k3d-myapp get svc nginx \
    -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

echo "Application endpoint: http://$APP_IP"

curl -fsS "http://$APP_IP/health"

echo
```

Expected:

```json
{"status":"ok"}
```

---

### Step 2 — Verify Database Schema

Check whether the application successfully initialized
the incidents table:

```bash
kubectl --context k3d-myapp exec deployment/db -- \
    psql -U appuser -d statustracker \
    -c "SELECT to_regclass('public.incidents');"
```

Expected:

```text
incidents
```

If the incidents table is missing, inspect the Flask logs:

```bash
kubectl --context k3d-myapp \
    logs deployment/flask --tail=60
```

Inspect the Flask pods:

```bash
kubectl --context k3d-myapp \
    describe pods -l app=flask
```

Do not manually create the incidents table to bypass
application initialization errors.

---

### Step 3 — Verify and Seed Database Records

Check the existing record count:

```bash
kubectl --context k3d-myapp exec deployment/db -- \
    psql -U appuser -d statustracker \
    -c 'SELECT COUNT(*) FROM incidents;'
```

Seed the database only if the incidents table is empty:

```bash
(
    set -Eeuo pipefail

    ROWS=$(kubectl --context k3d-myapp exec deployment/db -- \
        psql -U appuser -d statustracker \
        -tAc 'SELECT COUNT(*) FROM incidents;')

    echo "Current incident count: $ROWS"

    if [ "$ROWS" -eq 0 ]; then
        kubectl --context k3d-myapp exec deployment/flask -- \
            python3 /app/seed.py --rows 50000
    elif [ "$ROWS" -lt 50000 ]; then
        echo "Partial dataset detected. Investigate before reseeding."
        exit 1
    else
        echo "Database already contains sufficient records."
    fi
)
```

Verify the record count again:

```bash
kubectl --context k3d-myapp exec deployment/db -- \
    psql -U appuser -d statustracker \
    -c 'SELECT COUNT(*) FROM incidents;'
```

Expected:

```text
50000
```

An existing dataset containing more than 50,000 records
may also be valid.

---

### Step 4 — Optimize Database

```bash
./scripts/optimize-database.sh
```

Verify database indexes:

```bash
kubectl --context k3d-myapp exec deployment/db -- \
    psql -U appuser -d statustracker \
    -c "SELECT indexname FROM pg_indexes WHERE tablename='incidents';"
```

Expected indexes:

```text
incidents_pkey
idx_incidents_status_created
```

---

### Step 5 — Deploy Monitoring and Backup

```bash
time ./scripts/deploy-monitoring.sh
```

If monitoring deployment fails, follow the Helm troubleshooting
procedures in Section 1.

Once monitoring is healthy:

```bash
./scripts/deploy-backup.sh && \
    ./scripts/backup-database.sh
```

Expected:

```text
snapshot <snapshot-id> saved
Database backup completed.
```

---

### Step 6 — Collect and Validate Security Evidence

```bash
(
    set -Eeuo pipefail
    umask 077

    export TEAM_REPO_REMOTE="git@github.com:LincolnKoskela/INET-4031-LAB-01.git"

    if [ -x "$HOME/cybersecurity-governance-venv/bin/checkov" ]; then
        export CHECKOV="$HOME/cybersecurity-governance-venv/bin/checkov"
        export PATH="$HOME/cybersecurity-governance-venv/bin:$PATH"
    fi

    AUDIT_LOG=$(mktemp)

    ./capstone/cybersecurity-governance/collect-evidence.sh \
        | tee "$AUDIT_LOG"

    EVIDENCE=$(sed -n 's/^Evidence directory:[[:space:]]*//p' \
        "$AUDIT_LOG" | tail -n 1)

    if [ -z "$EVIDENCE" ] || [ ! -d "$EVIDENCE" ]; then
        echo "Could not identify the newly generated evidence directory."
        echo "Inspect the audit output: $AUDIT_LOG"
        exit 1
    fi

    ./scripts/validate-evidence.sh "$EVIDENCE"

    ./checkpoint.sh
)
```

Expected:

```text
SECURITY EVIDENCE VALIDATION: PASS
```

If the evidence directory cannot be identified automatically,
inspect the audit output and manually select the newly
generated directory before running the validator.

Do not validate evidence from a previous rehearsal.

---

# 3. Final Recovery Verification

After recovering from either deployment issue, verify the
complete environment before continuing the demonstration.

## Environment Checkpoint

```bash
time ./checkpoint.sh
```

## Kubernetes Workloads

```bash
kubectl --context k3d-myapp get pods -A

kubectl --context k3d-myapp get deployments -A

kubectl --context k3d-myapp get pvc -A
```

## Application Functionality

```bash
APP_IP=$(kubectl --context k3d-myapp get svc nginx \
    -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

curl -fsS "http://$APP_IP/health"

echo

curl -fsS "http://$APP_IP/incidents" | jq '.[0:3]'
```

## Database Persistence

```bash
kubectl --context k3d-myapp exec deployment/db -- \
    psql -U appuser -d statustracker \
    -c 'SELECT COUNT(*) FROM incidents;'
```

## Monitoring Functionality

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

If all required checks pass, continue with the remaining
demonstration steps in the main README.

---

# 4. Quick Troubleshooting Reference

| Symptom | First Command | Recovery Section |
|---|---|---|
| Helm connection timeout | `helm repo list` | Section 1 |
| DNS resolution failure | `getent hosts prometheus-community.github.io` | Section 1 |
| Monitoring pods unhealthy | `kubectl --context k3d-myapp get pods -n monitoring` | Section 1 |
| Database rollout timeout | `kubectl --context k3d-myapp get pods -l app=db` | Section 2 |
| Persistent storage pending | `kubectl --context k3d-myapp get pvc` | Section 2 |
| Database image download failure | `kubectl --context k3d-myapp describe pods -l app=db` | Section 2 |
| Database container restarting | `kubectl --context k3d-myapp logs deployment/db --previous` | Section 2 |
| Database health probe failure | `kubectl --context k3d-myapp logs deployment/db --tail=60` | Section 2 |
| Missing incidents table | `kubectl --context k3d-myapp logs deployment/flask --tail=60` | Section 2 |
| Environment verification failure | `./checkpoint.sh` | Section 3 |

---

# 5. Validation Results

Following the implemented reliability improvements, the automated
rebuild completed successfully in 207 seconds.

| Validation | Result |
|---|---|
| Automated rebuild | 207 seconds |
| Running pods | 14/14 |
| Container restarts | 0 |
| Environment checkpoint | PASS |
| RBAC | 8/8 PASS |
| Network isolation | 4/4 PASS |
| Critical image vulnerabilities | 0 |
| Security evidence validation | PASS |

---

## Recovery Limitations

- Recovery commands assume the latest repository, correct Kubernetes
  context, and installed rebuild prerequisites.
- The Helm recovery procedure previously succeeded.
- The database recovery procedure with the latest fixes has not
  been independently tested.
- Additional diagnostic procedures are contingency measures and
  have not all been exercised during rehearsals.
- External network outages may prevent recovery.
- Database storage corruption requires further investigation and
  potentially a controlled restoration procedure.
- A manually resumed rebuild must be reported as a recovery rather
  than an uninterrupted automated rebuild.

## Stop Conditions

Stop troubleshooting and investigate further if:

- The Kubernetes context is incorrect.
- Persistent storage reports corruption or conflicting access.
- Multiple PostgreSQL instances are accessing the same volume.
- Database authentication repeatedly fails.
- External repository connectivity cannot be restored.
- Required security validation checks fail.
- Recovery would require modifying another team's environment.

Do not bypass security controls or destroy persistent data
to complete the demonstration.

---

[Return to Main README](README.md)