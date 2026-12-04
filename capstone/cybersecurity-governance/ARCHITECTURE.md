# Cybersecurity and Governance Architecture

## Overview

The existing statustracker application runs inside a
three-node k3d Kubernetes cluster on a university VM.

## Architecture Diagram

    University VM
    |
    +-- k3d Kubernetes Cluster
    |   |
    |   +-- Nginx
    |       |
    |       +-- Flask (3 replicas)
    |           |
    |           +-- PostgreSQL
    |
    +-- Prometheus Monitoring
    |
    +-- Security Evidence Collection
        |
        +-- Trivy
        +-- Gitleaks
        +-- kube-score
        +-- Checkov
        +-- Kubernetes RBAC checks
        +-- NetworkPolicy tests
        |
        +-- Timestamped Evidence Directory
            |
            +-- Security Control Matrix
            +-- Risk Register
            +-- Governance Policies

## What We Changed and Why

- Updated container packages to reduce vulnerabilities.
- Corrected application file permissions for non-root execution.
- Consolidated Flask security settings into its deployment manifest.
- Added liveness and readiness probes.
- Verified existing RBAC and NetworkPolicy controls.
- Automated repeatable security evidence collection.
- Created governance documentation for compliance review.

## Verified Results

- Image findings reduced from 130 to 59.
- Zero remaining CRITICAL image findings.
- Manifest findings reduced from 53 to 41.
- Eight RBAC checks matched expectations.
- Four network connectivity tests matched expectations.
- Three Flask replicas successfully deployed.
- Application health endpoint returned HTTP 200.
- Partial evidence collection completed in 17.34 seconds.

## Limitations

Full-history Gitleaks scanning, complete evidence timing,
remaining finding triage and clean rebuild validation
are pending.

No additional paid infrastructure was introduced.

## Final Automation Verification

Full evidence collection completed in 16.458 seconds.
Gitleaks reported zero unresolved findings after four
documented, finding-specific false-positive exceptions.
All eight RBAC checks and four network tests matched
their expected outcomes.

## Final Automation Verification

Full evidence collection completed in 16.458 seconds.
Gitleaks reported zero unresolved findings after four
documented, finding-specific false-positive exceptions.
All eight RBAC checks and four network tests matched
their expected outcomes.
