#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(git rev-parse --show-toplevel)"

CLUSTER="myapp"
EXPECTED_SUBNET="100.97.4.0/24"
EXPECTED_REMOTE="git@github.com:LincolnKoskela/INET-4031-LAB-01.git"

echo "===== TEAM 4 ENVIRONMENT TEARDOWN ====="

test "$(git remote get-url origin)" = "$EXPECTED_REMOTE"

if ! k3d cluster list -o json |
    jq -e 'any(.[]; .name == "myapp")' >/dev/null; then
    echo "Team 4 cluster already absent."
    exit 0
fi

SUBNET=$(docker network inspect k3d-myapp \
    --format '{{(index .IPAM.Config 0).Subnet}}')

if [ "$SUBNET" != "$EXPECTED_SUBNET" ]; then
    echo "ERROR: Unexpected subnet. Aborting."
    exit 1
fi

echo "Cluster: $CLUSTER"
echo "Subnet: $SUBNET"
echo "WARNING: Cluster workloads and persistent data will be deleted."

read -r -p "Type DELETE-myapp to confirm: " CONFIRM

test "$CONFIRM" = "DELETE-myapp"

START=$(date +%s)

k3d cluster delete "$CLUSTER"

if k3d cluster list -o json |
    jq -e 'any(.[]; .name == "myapp")' >/dev/null; then
    echo "ERROR: Cluster still exists."
    exit 1
fi

echo "Teardown completed in $(($(date +%s)-START)) seconds."
echo "TEAM 4 TEARDOWN: PASS"
