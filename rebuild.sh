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

export CHECKOV="${CHECKOV:-$HOME/cybersecurity-governance-venv/bin/checkov}"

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

    SUBNET=$(docker network inspect k3d-myapp \
        --format '{{(index .IPAM.Config 0).Subnet}}')

    if [ "$SUBNET" != "100.97.4.0/24" ]; then
        echo "ERROR: Unexpected cluster subnet."
        exit 1
    fi

    k3d cluster start myapp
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
    --max-time 5 http://100.97.4.2/health

echo "===== SECURITY AND COMPLIANCE AUDIT ====="

./capstone/cybersecurity-governance/collect-evidence.sh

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
