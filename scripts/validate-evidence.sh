#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(git rev-parse --show-toplevel)"

OUT="${1:?Provide the evidence directory}"

test -s "$OUT/summary.txt"

echo "===== VALIDATING SECURITY EVIDENCE ====="

for check in nodes pods deployment networkpolicies \
    workload-identity trivy-image trivy-manifests \
    gitleaks health; do

    grep -Fx "$check: exit code 0" "$OUT/summary.txt"
done

echo "===== VALIDATING RBAC ====="

test "$(grep -c 'PASS' "$OUT/rbac-checks.txt")" -eq 8

if grep -q 'FAIL' "$OUT/rbac-checks.txt"; then
    echo "RBAC validation failed."
    exit 1
fi

echo "RBAC: 8/8 PASS"

echo "===== VALIDATING NETWORK ISOLATION ====="

ACTUAL=$(awk '/Exit code:/ {print $NF}' \
    "$OUT/netpol-tests.txt" | paste -sd, -)

test "$ACTUAL" = "0,1,1,0"

echo "Network isolation: 4/4 PASS"

echo "===== VALIDATING IMAGE SECURITY ====="

jq -e '
    ([.Results[]? | .Vulnerabilities[]? |
    select(.Severity == "CRITICAL")] | length) == 0
' "$OUT/trivy-image.json" >/dev/null

echo "Critical image vulnerabilities: 0"

grep -Fx "Runtime target: PASS" "$OUT/summary.txt"

echo "SECURITY EVIDENCE VALIDATION: PASS"
