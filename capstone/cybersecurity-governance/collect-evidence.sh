#!/usr/bin/env bash

set -u
umask 077

ROOT="$(git rev-parse --show-toplevel)" || exit 1
cd "$ROOT" || exit 1

CAPSTONE="$ROOT/capstone/cybersecurity-governance"
OUT="$CAPSTONE/evidence/$(date +%Y-%m-%d-%H%M%S)"
CHECKOV="${CHECKOV:-$HOME/cybersecurity-governance-venv/bin/checkov}"
START=$(date +%s)

mkdir -p "$OUT"

run_check() {
    local name="$1"
    shift
    echo "Running $name..."
    "$@" > "$OUT/$name.txt" 2>&1
    local rc=$?
    echo "$name: exit code $rc" | tee -a "$OUT/summary.txt"
}

echo "Security Evidence Collection" | tee "$OUT/summary.txt"
date -u | tee -a "$OUT/summary.txt"

# Verify Kubernetes context
CONTEXT=$(kubectl config current-context)
if [ "$CONTEXT" != "k3d-myapp" ]; then
    echo "Unexpected Kubernetes context: $CONTEXT"
    exit 1
fi

# Environment and workload evidence
run_check nodes kubectl get nodes
run_check pods kubectl get pods -n default
run_check deployment kubectl get deployment flask -n default
run_check networkpolicies kubectl get networkpolicy -n default
run_check workload-identity kubectl exec deployment/flask -n default -- id

kubectl get deployment flask -n default -o json |
    jq '.spec.template.spec.containers[] |
    {name,image,securityContext,resources,livenessProbe,readinessProbe}' \
    > "$OUT/workload-security.json"

# Image vulnerability scan
IMAGE=$(kubectl get deployment flask -n default \
    -o jsonpath='{.spec.template.spec.containers[0].image}')

run_check trivy-image trivy image \
    --image-src docker \
    --severity HIGH,CRITICAL \
    --format json \
    --output "$OUT/trivy-image.json" "$IMAGE"

# Configuration scans
run_check trivy-manifests trivy config manifests/ \
    --format json --output "$OUT/trivy-manifests.json"

run_check kube-score kube-score score manifests/*.yaml

run_check checkov-manifests "$CHECKOV" -d manifests/ --compact
run_check checkov-infrastructure "$CHECKOV" -d infrastructure/ --compact

# Repository secrets scan
if [ -n "${TEAM_REPO_REMOTE:-}" ] &&
   [ "$(git remote get-url origin)" = "$TEAM_REPO_REMOTE" ]; then
    run_check gitleaks gitleaks git --redact=100 --log-opts="--all" \
        --report-format json \
        --report-path "$OUT/gitleaks-report.json" .
else
    echo "Gitleaks: SKIPPED - team repository not confirmed" |
        tee -a "$OUT/summary.txt"
fi

# RBAC verification
rbac_check() {
    local account="$1" verb="$2" resource="$3" expected="$4"
    local actual
    actual=$(kubectl auth can-i "$verb" "$resource" \
        --as="system:serviceaccount:default:$account" \
        -n default)

    printf '%s %s %s | Expected: %s | Actual: %s' \
        "$account" "$verb" "$resource" "$expected" "$actual"

    if [ "$actual" = "$expected" ]; then
        echo " | PASS"
    else
        echo " | FAIL"
    fi
}

{
    rbac_check flask-app get configmaps yes
    rbac_check flask-app list configmaps yes
    rbac_check flask-app get secrets no
    rbac_check flask-app delete configmaps no
    rbac_check flask-app create pods no
    rbac_check default get configmaps no
    rbac_check default get secrets no
    rbac_check default create pods no
} > "$OUT/rbac-checks.txt" 2>&1

# NetworkPolicy verification
DB_IP=$(kubectl get pods -n default -l app=db \
    --field-selector=status.phase=Running \
    -o jsonpath='{.items[0].status.podIP}')

FLASK_IP=$(kubectl get pods -n default -l app=flask \
    --field-selector=status.phase=Running \
    -o jsonpath='{.items[0].status.podIP}')

{
    echo "NP01: Flask to database - Expected ALLOWED"
    kubectl exec deployment/flask -- python3 -c \
        "import socket; socket.create_connection(('$DB_IP',5432),5); print('Connected')"
    echo "Exit code: $?"

    echo "NP02: Nginx to database - Expected BLOCKED"
    kubectl exec deployment/nginx -- nc -z -w 5 "$DB_IP" 5432
    echo "Exit code: $?"

    echo "NP03: Database to Flask - Expected BLOCKED"
    kubectl exec deployment/db -- nc -z -w 5 "$FLASK_IP" 5000
    echo "Exit code: $?"

    echo "NP04: Nginx to Flask - Expected ALLOWED"
    kubectl exec deployment/nginx -- nc -z -w 5 "$FLASK_IP" 5000
    echo "Exit code: $?"
} > "$OUT/netpol-tests.txt" 2>&1

# Application health
run_check health curl --fail --max-time 10 -i \
    http://100.97.4.2/health

# Execution time
ELAPSED=$(($(date +%s) - START))

echo "Elapsed time: $ELAPSED seconds" | tee -a "$OUT/summary.txt"
echo "Evidence directory: $OUT"

if [ "$ELAPSED" -lt 300 ]; then
    echo "Runtime target: PASS" | tee -a "$OUT/summary.txt"
else
    echo "Runtime target: FAIL" | tee -a "$OUT/summary.txt"
fi

echo "Review evidence and redact sensitive information before committing."
