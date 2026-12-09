#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

CONTEXT="k3d-myapp"
PYTHON="$HOME/cybersecurity-governance-venv/bin/python"

k() {
    kubectl --context "$CONTEXT" "$@"
}

test -x "$PYTHON"

WORKDIR=$(mktemp -d)
export BUCKET_STATUS_FILE="$WORKDIR/bucket-status"
PF_PID=""

cleanup() {
    if [ -n "$PF_PID" ]; then
        kill "$PF_PID" 2>/dev/null || true
        wait "$PF_PID" 2>/dev/null || true
    fi
    rm -rf "$WORKDIR"
}

trap cleanup EXIT

echo "===== CONNECTING TO MINIO ====="

k -n backup port-forward svc/minio :9000 \
    --address 127.0.0.1 > "$WORKDIR/port-forward.log" 2>&1 &

PF_PID=$!
MINIO_PORT=""

for attempt in $(seq 1 30); do
    MINIO_PORT=$(sed -nE \
        's/.*127\.0\.0\.1:([0-9]+) ->.*/\1/p' \
        "$WORKDIR/port-forward.log" | head -n 1)

    if [ -n "$MINIO_PORT" ]; then
        break
    fi

    kill -0 "$PF_PID"
    sleep 1
done

test -n "$MINIO_PORT"

echo "===== LOADING BACKUP CREDENTIALS ====="

secret_value() {
    k -n backup get secret minio-credentials \
        -o "jsonpath={.data.$1}" | base64 -d
}

export AWS_ACCESS_KEY_ID="$(secret_value MINIO_ROOT_USER)"
export AWS_SECRET_ACCESS_KEY="$(secret_value MINIO_ROOT_PASSWORD)"
export RESTIC_PASSWORD="$(secret_value RESTIC_PASSWORD)"
export MINIO_ENDPOINT="http://127.0.0.1:${MINIO_PORT}"
export RESTIC_REPOSITORY="s3:${MINIO_ENDPOINT}/backups"

test -n "$AWS_ACCESS_KEY_ID"
test -n "$AWS_SECRET_ACCESS_KEY"
test -n "$RESTIC_PASSWORD"

echo "===== CHECKING BACKUP BUCKET ====="

"$PYTHON" - <<'PY'
import os
import boto3
from botocore.config import Config

s3 = boto3.client(
    "s3",
    endpoint_url=os.environ["MINIO_ENDPOINT"],
    region_name="us-east-1",
    config=Config(s3={"addressing_style": "path"})
)

buckets = s3.list_buckets()["Buckets"]

if not any(b["Name"] == "backups" for b in buckets):
    s3.create_bucket(Bucket="backups")
    print("Backup bucket created.")
else:
    print("Backup bucket already exists.")

objects = s3.list_objects_v2(Bucket="backups", MaxKeys=1)
with open(os.environ["BUCKET_STATUS_FILE"], "w") as f:
    f.write("empty" if objects.get("KeyCount", 0) == 0 else "existing")
PY

echo "===== INITIALIZING RESTIC ====="

if [ "$(cat "$BUCKET_STATUS_FILE")" = "empty" ]; then
    restic init
else
    restic cat config >/dev/null
fi

echo "===== BACKING UP DATABASE ====="

k exec deployment/db -- \
    pg_dump -U appuser -d statustracker \
    > "$WORKDIR/statustracker.sql"

test -s "$WORKDIR/statustracker.sql"

cd "$WORKDIR"
restic backup statustracker.sql

echo "===== VERIFYING SNAPSHOT ====="

restic snapshots

echo "Database backup completed."
