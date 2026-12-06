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

helm repo add prometheus-community \
    https://prometheus-community.github.io/helm-charts \
    --force-update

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
