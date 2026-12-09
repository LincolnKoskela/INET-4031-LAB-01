#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"

CONTEXT="k3d-myapp"

if [ "$(kubectl config current-context)" != "$CONTEXT" ]; then
    echo "ERROR: Unexpected Kubernetes context."
    exit 1
fi

echo "===== CONFIGURING HELM ====="

for attempt in 1 2 3; do
    echo "Helm repository connection attempt $attempt/3"

    if helm repo add prometheus-community \
        https://prometheus-community.github.io/helm-charts \
        --force-update; then
        echo "Helm repository configured successfully."
        break
    fi

    if [ "$attempt" -eq 3 ]; then
        echo "ERROR: Helm repository connection failed after 3 attempts."
        exit 1
    fi

    echo "Connection failed. Retrying in 5 seconds..."
    sleep 5
done

echo "===== DEPLOYING PROMETHEUS ====="

helm upgrade --install prometheus \
    prometheus-community/prometheus \
    --version 29.35.0 \
    --namespace monitoring \
    --create-namespace \
    --kube-context "$CONTEXT" \
    -f week-5/prometheus-values.yaml \
    --wait \
    --timeout 180s

kubectl --context "$CONTEXT" get pods -n monitoring

echo "Monitoring deployment completed."
