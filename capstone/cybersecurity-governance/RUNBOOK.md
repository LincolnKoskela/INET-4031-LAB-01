# Cybersecurity and Governance Runbook

## Purpose

This runbook documents how to operate, validate,
troubleshoot, and recover the Team 4 Incident Tracking
Application and its cybersecurity controls.

## Prerequisites

- RHEL environment with required tools installed.
- Docker, k3d, kubectl, Helm, Git, curl, and jq.
- Trivy, Gitleaks, kube-score, Checkov, and Restic.
- Python virtual environment with required packages.
- Access to the Team 4 GitHub repository.
- Kubernetes cluster: myapp.
- Kubernetes context: k3d-myapp.

See TOOL-VERSIONS.txt and requirements.txt for dependencies.

## 1. Environment Health Check

From the repository root:

    time ./checkpoint.sh

Inspect individual resources when necessary:

    kubectl --context k3d-myapp get nodes
    kubectl --context k3d-myapp get pods -A
    kubectl --context k3d-myapp get networkpolicy
    kubectl --context k3d-myapp get pvc -A

Confirm that nodes are Ready, application deployments
are healthy, and persistent volume claims are Bound.

## 2. Application Operations

Retrieve the application endpoint:

    APP_IP=$(kubectl --context k3d-myapp get svc nginx -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

Verify application functionality:

    curl -fsS "http://$APP_IP/health"
    curl -fsS "http://$APP_IP/incidents" | jq '.[0:3]'

The health endpoint should return a successful response.
The incidents endpoint should return database records.

## 3. Security Evidence Collection

From the repository root:

    export TEAM_REPO_REMOTE="git@github.com:LincolnKoskela/INET-4031-LAB-01.git"
    time ./capstone/cybersecurity-governance/collect-evidence.sh

Locate the latest evidence directory:

    EVIDENCE=$(find capstone/cybersecurity-governance/evidence -mindepth 1 -maxdepth 1 -type d -name '20??-??-??-??????' | sort | tail -n 1)

Validate the collected evidence:

    ./scripts/validate-evidence.sh "$EVIDENCE"

Review summary.txt and individual security reports.

Expected results:

- Eight successful RBAC authorization checks.
- Four successful network isolation tests.
- Zero CRITICAL image vulnerabilities in the validated scan.
- Successful application health check.
- Evidence collection completed within five minutes.

Review remaining scanner findings against controls.csv
and risk-register.md.

## 4. Database Backup

From the repository root:

    ./scripts/backup-database.sh

Confirm successful database backup and Restic snapshot
creation.

The backup repository is hosted in MinIO. Backups that
must survive cluster deletion should be preserved outside
the cluster before teardown.

## 5. Troubleshooting

### Flask deployment failure

    kubectl --context k3d-myapp describe deployment flask
    kubectl --context k3d-myapp logs deployment/flask
    kubectl --context k3d-myapp get events --sort-by=.lastTimestamp

Verify image availability, file permissions, credentials,
resource limits, and workload security settings.

Application files must be readable by UID 1000.

### Database connectivity failure

    kubectl --context k3d-myapp logs deployment/db
    kubectl --context k3d-myapp get svc db
    kubectl --context k3d-myapp get networkpolicy

Verify database availability, credentials, and the
network policy allowing Flask to communicate with PostgreSQL.

### Monitoring failure

    kubectl --context k3d-myapp -n monitoring get pods
    kubectl --context k3d-myapp -n monitoring get svc

Review Prometheus deployment status and scrape targets.
The monitoring deployment includes Helm repository retry
logic for temporary connection failures.

### Security validation failure

Review the individual evidence reports and determine
whether the failure represents a security finding,
configuration issue, or scanner execution error.

Do not disable security controls simply to pass a test.

## 6. Environment Recovery and Rebuild

Preserve required backups and evidence before deletion.

Verify the correct repository, cluster, and context.

For an authorized complete environment teardown:

    time ./destroy.sh

Enter DELETE-myapp when prompted.

Verify that only the intended cluster was removed:

    k3d cluster list

Clone the implementation from GitHub:

    cd "$HOME"
    REBUILD_DIR="$HOME/team4-recovery-$(date +%Y%m%d-%H%M%S)"
    git clone --branch capstone-cybersecurity git@github.com:LincolnKoskela/INET-4031-LAB-01.git "$REBUILD_DIR"
    cd "$REBUILD_DIR"

Execute the automated rebuild:

    set -o pipefail
    time ./rebuild.sh 2>&1 | tee "$HOME/team4-recovery.log"

Verify the recovered environment:

    time ./checkpoint.sh

Repeat application functionality and security checks.

The rebuild creates a fresh environment with 50,000
synthetic database records. It does not automatically
restore historical application data.

Historical backup restoration requires separate validation.

## 7. Shared Environment Safety

- Use the explicit k3d-myapp Kubernetes context.
- Never modify or delete another team's environment.
- Do not perform broad Docker or Kubernetes cleanup.
- Do not use sudo on the shared course VM.
- Treat Ansible and OpenTofu configurations as reference
  material where required by course operating rules.
- Review evidence before committing it to GitHub.
- Never commit credentials or unredacted secrets.

## 8. Recorded Validation Results

| Validation | Recorded Result |
|---|---|
| December 6 automated rebuild | 172.643 seconds |
| Environment checkpoint | PASS |
| Database seed records | 50,000 |
| Flask replicas | 3 |
| Prometheus targets | 10/10 UP |
| RBAC authorization | 8/8 PASS |
| Network isolation | 4/4 PASS |
| CRITICAL image vulnerabilities | 0 |
| Database backup | PASS |
| Evidence validation | PASS |

These results reflect recorded rehearsal measurements.
Execution times and scanner findings may vary.

## 9. Known Limitations

- Remaining HIGH vulnerabilities require continued review.
- External repositories may affect rebuild reliability.
- Helm retry failure handling has not been fully tested.
- Historical database restoration remains untested.
- Formal acceptance of remaining risks requires review.
- Course approval of the custom checkpoint and automated
  backup port-forward procedure remains unconfirmed.

## Related Documentation

- [Architecture](ARCHITECTURE.md)
- [Control Matrix](controls.csv)
- [Risk Register](risk-register.md)
- [Rebuild Gaps](REBUILD-GAPS.md)
- [Tool Versions](TOOL-VERSIONS.txt)
- [Security Policies](policies/)
- [Security Evidence](evidence/)
- [Final QA Report](../../docs/qa-report-final.md)
