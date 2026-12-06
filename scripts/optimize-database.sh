#!/usr/bin/env bash
set -Eeuo pipefail

CONTEXT="k3d-myapp"

echo "===== CONFIGURING DATABASE OPTIMIZATIONS ====="

kubectl --context "$CONTEXT" -n default \
    exec -i deployment/db -- \
    psql -U appuser -d statustracker -v ON_ERROR_STOP=1 <<'SQL'

CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

CREATE INDEX IF NOT EXISTS idx_incidents_status_created
ON public.incidents (status, created_at DESC);

ANALYZE public.incidents;

SQL

echo "===== VERIFYING DATABASE INDEX ====="

kubectl --context "$CONTEXT" -n default \
    exec deployment/db -- \
    psql -U appuser -d statustracker \
    -c "SELECT indexname FROM pg_indexes WHERE tablename='incidents';"

echo "Database optimization completed."
