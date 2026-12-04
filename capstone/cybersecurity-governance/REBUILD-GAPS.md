# Rebuild Gap Log

## Gap 1: Non-root container file permissions

Problem:
The remediated container could not start because application
files were owned by root with restrictive permissions.

Resolution:
Added COPY --chmod=644 instructions to the Dockerfile.

Verification:
The container ran successfully as UID 1000 and the
Kubernetes deployment returned HTTP 200.

Status: Resolved in existing environment.

## Gap 2: Deployment configuration drift

Problem:
The saved Flask manifest did not contain all security
settings configured in the live deployment.

Resolution:
Consolidated security context, resource settings,
ServiceAccount, remediated image tag and health probes.

Verification:
Successful rollout and HTTP 200 response.

Status: Resolved in existing environment.

## Gap 3: Local image availability

Problem:
A fresh cluster requires the remediated image to be
built and imported before deployment.

Resolution:
Documented build and import commands in RUNBOOK.md.

Status: Pending clean rebuild verification.

## Gap 4: Evidence collection portability

Problem:
The evidence script currently assumes the existing cluster
context, health endpoint and Checkov environment.

Resolution:
Document prerequisites and verify on the rebuild environment.

Status: Pending.

## Fresh Rebuild

A complete clean-environment rebuild has not yet been performed.
Record additional gaps and verified resolutions during testing.
