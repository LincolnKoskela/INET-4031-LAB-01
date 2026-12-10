# Rebuild Errors and Recovery

## 1. Helm Repository Connection Timeout

**Problem:** During a rehearsal, Helm timed out connecting to the Prometheus repository, stopping the automated rebuild during monitoring deployment.

**Solution:** Added retry logic to attempt the repository connection up to three times before failing.

**Commit:** `b9ce312` — Add retry logic for Helm repository connection.

### Live Demo Recovery

If the rebuild fails at the Helm repository connection, remain in the rebuild repository and execute:

```bash
(
    set -Eeuo pipefail
    umask 077

    export TEAM_REPO_REMOTE="git@github.com:LincolnKoskela/INET-4031-LAB-01.git"

    ./scripts/deploy-monitoring.sh
    ./scripts/deploy-backup.sh
    ./scripts/backup-database.sh

    APP_IP=$(kubectl --context k3d-myapp get svc nginx -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
    curl -fsS "http://$APP_IP/health"

    ./capstone/cybersecurity-governance/collect-evidence.sh

    EVIDENCE=$(find capstone/cybersecurity-governance/evidence -mindepth 1 -maxdepth 1 -type d -name '20??-??-??-??????' | sort | tail -n 1)

    test -n "$EVIDENCE"

    ./scripts/validate-evidence.sh "$EVIDENCE"
    ./checkpoint.sh
)
```

If monitoring fails again, stop and investigate the connection failure.

---

## 2. PostgreSQL Deployment Timeout

**Problem:** Persistent storage provisioning and the PostgreSQL image download exceeded the original 120-second deployment timeout. During recovery, we also discovered an incorrect database health probe and a potential storage conflict caused by the rolling update strategy.

**Solution:**

- Increased the database deployment timeout from 120 to 240 seconds.
- Corrected the database health probe to reference statustracker.
- Changed the PostgreSQL deployment strategy from RollingUpdate to Recreate to prevent overlapping database instances.

**Commit:** `a510370` — Improve PostgreSQL deployment reliability.

### Live Demo Recovery

If the rebuild fails during the database rollout, inspect the database:

```bash
kubectl --context k3d-myapp get pods -o wide

kubectl --context k3d-myapp get pvc

kubectl --context k3d-myapp describe pods -l app=db

kubectl --context k3d-myapp logs deployment/db --tail=40

kubectl --context k3d-myapp rollout status deployment/db --timeout=240s

kubectl --context k3d-myapp exec deployment/db -- pg_isready -U appuser -d statustracker
```

If the database becomes ready and the failure occurred before Flask deployment, resume the remaining stages:

```bash
(
    set -Eeuo pipefail
    umask 077

    export TEAM_REPO_REMOTE="git@github.com:LincolnKoskela/INET-4031-LAB-01.git"

    ./scripts/deploy-app.sh

    ROWS=$(kubectl --context k3d-myapp exec deployment/db -- psql -U appuser -d statustracker -tAc 'SELECT COUNT(*) FROM incidents;')

    if [ "$ROWS" -eq 0 ]; then
        kubectl --context k3d-myapp exec deployment/flask -- python3 /app/seed.py --rows 50000
    fi

    ./scripts/optimize-database.sh
    ./scripts/deploy-monitoring.sh
    ./scripts/deploy-backup.sh
    ./scripts/backup-database.sh

    APP_IP=$(kubectl --context k3d-myapp get svc nginx -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
    curl -fsS "http://$APP_IP/health"

    ./capstone/cybersecurity-governance/collect-evidence.sh

    EVIDENCE=$(find capstone/cybersecurity-governance/evidence -mindepth 1 -maxdepth 1 -type d -name '20??-??-??-??????' | sort | tail -n 1)

    test -n "$EVIDENCE"

    ./scripts/validate-evidence.sh "$EVIDENCE"
    ./checkpoint.sh
)
```

If the database remains unhealthy, reports storage errors, or the incidents table is missing, stop and investigate. Do not manually delete persistent storage.

---

## Validation Results

Following the improvements, the automated rebuild completed successfully in 207 seconds.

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

Recovery commands assume the latest repository, correct Kubernetes context, and installed rebuild prerequisites, including the Checkov environment.

The Helm recovery procedure previously succeeded. The database recovery procedure with the latest fixes has not been independently tested. A manually resumed rebuild must be reported as a recovery rather than an uninterrupted automated rebuild.
