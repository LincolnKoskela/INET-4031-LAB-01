#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

cd "$(git rev-parse --show-toplevel)"

START=$(date +%s)

trap 'echo "ERROR: Rebuild failed at line $LINENO"' ERR

echo "===== TEAM 4 AUTOMATED REBUILD ====="

echo "===== PREFLIGHT CHECKS ====="

for tool in docker k3d kubectl helm openssl \
    jq trivy gitleaks kube-score restic curl; do
    command -v "$tool" >/dev/null || {
        echo "Missing required tool: $tool"
        exit 1
    }
done

VENV="$HOME/cybersecurity-governance-venv"

if ! "$VENV/bin/python" -c 'import boto3, checkov' 2>/dev/null; then
    python3 -m venv "$VENV"
    "$VENV/bin/pip" install -r scripts/requirements-rebuild.txt
fi

export CHECKOV="$VENV/bin/checkov"
test -x "$CHECKOV"

export TEAM_REPO_REMOTE="git@github.com:LincolnKoskela/INET-4031-LAB-01.git"

if [ "$(git remote get-url origin)" != "$TEAM_REPO_REMOTE" ]; then
    echo "ERROR: Unexpected repository."
    exit 1
fi

docker info >/dev/null

echo "===== PROVISIONING KUBERNETES ====="

if k3d cluster list -o json | jq -e \
    'any(.[]; .name == "myapp")' >/dev/null; then

    echo "ERROR: Team 4 cluster already exists."
    echo "A clean rebuild requires an absent cluster."
    exit 1
else
    k3d cluster create myapp \
        --servers 1 \
        --agents 2 \
        --image docker.io/rancher/k3s:v1.35.5-k3s1 \
        --port "8094:80@loadbalancer" \
        --k3s-arg "--disable=traefik@server:0" \
        --subnet 100.97.4.0/24 \
        --wait \
        --timeout 120s
fi

kubectl config use-context k3d-myapp

kubectl --context k3d-myapp wait \
    --for=condition=Ready nodes --all --timeout=120s

echo "===== APPLICATION AND SECURITY ====="

./scripts/deploy-app.sh

echo "===== DATABASE SEEDING ====="

ROWS=$(kubectl --context k3d-myapp exec deployment/db -- \
    psql -U appuser -d statustracker \
    -tAc 'SELECT COUNT(*) FROM incidents;')

if [ "$ROWS" -eq 0 ]; then
    kubectl --context k3d-myapp exec deployment/flask -- \
        python3 /app/seed.py --rows 50000
else
    echo "Existing database records preserved: $ROWS"
fi

./scripts/optimize-database.sh

echo "===== MONITORING ====="

./scripts/deploy-monitoring.sh

echo "===== BACKUP INFRASTRUCTURE ====="

./scripts/deploy-backup.sh

echo "===== DATABASE BACKUP ====="

./scripts/backup-database.sh

echo "===== APPLICATION HEALTH ====="

curl --fail --retry 10 --retry-delay 2 \
    --max-time 5 "http://$(kubectl --context k3d-myapp get svc nginx -o jsonpath='{.status.loadBalancer.ingress[0].ip}')/health"

echo "===== SECURITY AND COMPLIANCE AUDIT ====="

AUDIT_LOG=$(mktemp)

./capstone/cybersecurity-governance/collect-evidence.sh | tee "$AUDIT_LOG"

EVIDENCE=$(sed -n 's/^Evidence directory: //p' "$AUDIT_LOG" | tail -n 1)

rm -f "$AUDIT_LOG"

test -n "$EVIDENCE"

./scripts/validate-evidence.sh "$EVIDENCE"

echo "===== ENVIRONMENT CHECKPOINT ====="

./checkpoint.sh

echo "===== FINAL DEPLOYMENT STATUS ====="

kubectl --context k3d-myapp get deployments -A

ELAPSED=$(($(date +%s) - START))

echo "Rebuild workflow completed in $ELAPSED seconds."

if [ "$ELAPSED" -le 600 ]; then
    echo "Runtime target: PASS"
else
    echo "Runtime target: FAIL"
    exit 1
fi
