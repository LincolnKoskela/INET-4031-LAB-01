# Cybersecurity and Governance Runbook

## Prerequisites

- Running statustracker Kubernetes cluster
- Kubernetes context: k3d-myapp
- Trivy, Gitleaks, kube-score, kubectl and jq
- Checkov installed in the Python virtual environment
- Tool versions documented in TOOL-VERSIONS.txt

## Verify Environment

kubectl get nodes
kubectl get pods
kubectl get networkpolicy

## Build Remediated Image

From the repository root:

docker build --network host -t week-2-flask:team4-remediated-v2 week-2/app

k3d image import week-2-flask:team4-remediated-v2 -c myapp

## Deploy

After the existing application infrastructure, credentials,
ServiceAccount and network policies are configured:

kubectl apply -f manifests/flask-deployment.yaml
kubectl rollout status deployment/flask --timeout=120s

## Collect Security Evidence

From capstone/cybersecurity-governance:

time ./collect-evidence.sh

For the confirmed team repository, set TEAM_REPO_REMOTE
to its exact origin URL before executing the script.

Review the timestamped evidence directory and summary.txt.

## Validate Results

- Confirm three healthy Flask replicas.
- Confirm HTTP 200 from the health endpoint.
- Verify all eight RBAC checks.
- Verify both allowed and both blocked network tests.
- Review vulnerability and configuration findings.
- Compare results against controls.csv.
- Confirm complete evidence collection takes under five minutes.

## Troubleshooting

If Flask cannot start, inspect pod logs and verify
application files are readable by UID 1000.

If the image is unavailable, rebuild and import it
into the correct k3d cluster.

Nonzero scanner exit codes require review to distinguish
security findings from execution errors.

Never commit exposed credentials or unreviewed reports.

## Rebuild Status

The existing environment has been validated.
A complete fresh-environment rebuild remains pending.

## Confirmed Team Repository

For full-history repository scanning:

    export TEAM_REPO_REMOTE="git@github.com:LincolnKoskela/INET-4031-LAB-01.git"
    time ./collect-evidence.sh

Verified complete execution time: 16.458 seconds.

## Confirmed Team Repository

For full-history repository scanning:

    export TEAM_REPO_REMOTE="git@github.com:LincolnKoskela/INET-4031-LAB-01.git"
    time ./collect-evidence.sh

Verified complete execution time: 16.458 seconds.
