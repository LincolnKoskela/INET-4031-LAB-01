#!/usr/bin/env bash
set -Eeuo pipefail

CONTEXT="k3d-myapp"

k() {
    kubectl --context "$CONTEXT" "$@"
}

echo "===== TEAM 4 ENVIRONMENT CHECKPOINT ====="

echo "===== KUBERNETES NODES ====="

k get nodes

k wait --for=condition=Ready nodes --all --timeout=30s

echo "===== APPLICATION DEPLOYMENTS ====="

for deployment in db flask nginx; do
    k -n default rollout status \
        deployment/"$deployment" --timeout=30s
done

echo "===== MONITORING ====="

k -n monitoring rollout status \
    deployment/prometheus-server --timeout=30s

k -n monitoring rollout status \
    deployment/prometheus-kube-state-metrics --timeout=30s

echo "===== BACKUP INFRASTRUCTURE ====="

k -n backup rollout status \
    deployment/minio --timeout=30s

echo "===== PERSISTENT STORAGE ====="

k get pvc -A

for item in default/db-data backup/minio-data; do
    NS="${item%/*}"
    PVC="${item#*/}"

    STATUS=$(k -n "$NS" get pvc "$PVC" \
        -o jsonpath='{.status.phase}')

    test "$STATUS" = "Bound"

    echo "$PVC: PASS"
done

echo "===== APPLICATION HEALTH ====="

APP_IP=$(k -n default get svc nginx \
    -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

test -n "$APP_IP"

curl --fail --silent --show-error \
    --max-time 10 "http://$APP_IP/health"

echo ""

echo "===== DATABASE CONNECTIVITY ====="

ROWS=$(k -n default exec deployment/db -- \
    psql -U appuser -d statustracker \
    -tAc 'SELECT COUNT(*) FROM incidents;')

echo "Incident records: $ROWS"

test "$ROWS" -ge 50000

echo "===== WORKLOAD SECURITY ====="

k -n default get deployment flask -o json |
    jq -e '
    .spec.template.spec as $s |
    $s.serviceAccountName == "flask-app" and
    ($s.containers[0].securityContext |
        .runAsNonRoot == true and
        .runAsUser == 1000 and
        .allowPrivilegeEscalation == false and
        .readOnlyRootFilesystem == true and
        (.capabilities.drop | index("ALL") != null))
    ' > /dev/null

echo "Flask security context: PASS"

echo "===== NETWORK POLICIES ====="

for policy in default-deny-ingress \
    allow-flask-to-postgres \
    allow-nginx-to-flask \
    allow-prometheus-to-flask \
    allow-ingress-to-nginx; do

    k -n default get networkpolicy "$policy" -o name
done

echo "===== RBAC ====="

test "$(k auth can-i get configmaps \
    --as=system:serviceaccount:default:flask-app \
    -n default)" = "yes"

test "$(k auth can-i get secrets \
    --as=system:serviceaccount:default:flask-app \
    -n default || true)" = "no"

echo "RBAC: PASS"

echo "===== FINAL POD STATUS ====="

k get pods -A

echo "========================================"
echo "CORE ENVIRONMENT CHECKPOINT: PASS"
echo "========================================"
