#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"

CONTEXT="k3d-myapp"
IMAGE="week-2-flask:team4-rebuild-$(git rev-parse --short HEAD)-$(date +%s)"

if [ "$(kubectl config current-context)" != "$CONTEXT" ]; then
    echo "ERROR: Unexpected Kubernetes context."
    exit 1
fi

k() {
    kubectl --context "$CONTEXT" -n default "$@"
}

echo "===== BUILDING FLASK IMAGE ====="

docker build --network host \
    -t "$IMAGE" week-2/app

echo "===== IMPORTING FLASK IMAGE ====="

k3d image import "$IMAGE" -c myapp

echo "===== CONFIGURING CREDENTIALS ====="

if k get secret flask-credentials >/dev/null 2>&1; then
    echo "Existing application credentials preserved."
else
    DB_PASSWORD="$(openssl rand -hex 24)"

    k create secret generic flask-credentials \
        --from-literal=POSTGRES_DB=statustracker \
        --from-literal=POSTGRES_USER=appuser \
        --from-literal=POSTGRES_PASSWORD="$DB_PASSWORD" \
        --from-literal=DATABASE_URL="postgresql://appuser:${DB_PASSWORD}@db:5432/statustracker"

    unset DB_PASSWORD
fi

echo "===== APPLYING ACCESS CONTROLS ====="

k apply -f manifests/flask-serviceaccount.yaml
k apply -f manifests/flask-role.yaml
k apply -f manifests/flask-rolebinding.yaml

echo "===== APPLYING NETWORK POLICIES ====="

k apply -f manifests/default-deny.yaml
k apply -f manifests/allow-flask-to-postgres.yaml
k apply -f manifests/allow-nginx-to-flask.yaml
k apply -f manifests/allow-prometheus-to-flask.yaml
k apply -f manifests/allow-ingress-to-nginx.yaml

echo "===== DEPLOYING DATABASE ====="

k apply -f manifests/db-data-persistentvolumeclaim.yaml
k apply -f manifests/db-service.yaml
k apply -f manifests/db-deployment.yaml

k rollout status deployment/db --timeout=120s

echo "===== VERIFYING DATABASE ====="

for attempt in $(seq 1 30); do
    if k exec deployment/db -- \
        pg_isready -U appuser -d statustracker; then
        break
    fi

    if [ "$attempt" -eq 30 ]; then
        echo "ERROR: Database not ready."
        exit 1
    fi

    sleep 2
done

echo "===== DEPLOYING FLASK ====="

k apply -f manifests/flask-service.yaml
kubectl set image --local \
    -f manifests/flask-deployment.yaml \
    flask="$IMAGE" -o yaml | k apply -f -

k rollout status deployment/flask --timeout=120s

echo "===== DEPLOYING NGINX ====="

k apply -f manifests/nginx-cm0-configmap.yaml
k apply -f manifests/nginx-service.yaml
k apply -f manifests/nginx-deployment.yaml

k rollout status deployment/nginx --timeout=120s

echo "===== APPLICATION STATUS ====="

k get pods
k get services

echo "Application deployment completed."
