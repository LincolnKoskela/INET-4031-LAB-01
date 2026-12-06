#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

cd "$(git rev-parse --show-toplevel)"

CONTEXT="k3d-myapp"

if [ "$(kubectl config current-context)" != "$CONTEXT" ]; then
    echo "ERROR: Unexpected Kubernetes context."
    exit 1
fi

k() {
    kubectl --context "$CONTEXT" "$@"
}

echo "===== CREATING BACKUP NAMESPACE ====="

k create namespace backup \
    --dry-run=client -o yaml | k apply -f -

echo "===== CONFIGURING MINIO CREDENTIALS ====="

if ! k -n backup get secret minio-credentials >/dev/null 2>&1; then
    PASSWORD="$(openssl rand -hex 24)"

    k -n backup create secret generic minio-credentials \
        --from-literal=MINIO_ROOT_USER=backupadmin \
        --from-literal=MINIO_ROOT_PASSWORD="$PASSWORD" \
        --from-literal=RESTIC_PASSWORD="$(openssl rand -hex 24)"

    unset PASSWORD
fi

echo "===== DEPLOYING MINIO ====="

k apply -f week-8/minio.yaml

k -n backup rollout status deployment/minio --timeout=120s

k -n backup get pods,svc,pvc

echo "MinIO deployment completed."
