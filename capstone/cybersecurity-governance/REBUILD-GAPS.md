# Rebuild Gap Log

Team 4 - The Technologist Masterz

Cybersecurity Governance and Compliance

Last updated: December 9, 2026

## Gap Summary

| ID | Gap | Status |
|---|---|---|
| G01 | Non-root container file permissions | Resolved |
| G02 | Deployment configuration drift | Resolved |
| G03 | Local image availability | Resolved |
| G04 | Evidence collection portability | Partially resolved |
| G05 | Database initialization and optimization | Resolved |
| G06 | Backup deployment and initialization | Resolved |
| G07 | Shared VM permissions and isolation | Mitigated |
| G08 | Helm repository connection timeout | Mitigated |
| G09 | Historical data preservation and restoration | Partially resolved |
| G10 | Independent rebuild verification | Pending |

## Gap 1: Non-root Container File Permissions

Problem:

The remediated container could not start because application
files were owned by root with restrictive permissions.

Resolution:

Added COPY --chmod=644 instructions to the Dockerfile.

Verification:

The container ran successfully as UID 1000 and the
Kubernetes deployment returned HTTP 200.

Status: Resolved.

## Gap 2: Deployment Configuration Drift

Problem:

The saved Flask manifest did not contain all security
settings configured in the live deployment.

Resolution:

Consolidated security context, resource settings,
ServiceAccount, image configuration, and health probes
into the deployment manifest.

Verification:

Successful rollout, three healthy Flask replicas,
and HTTP 200 response following automated rebuild.

Status: Resolved.

## Gap 3: Local Image Availability

Problem:

A fresh cluster requires the remediated application
image to be built and imported before deployment.

Resolution:

Automated container image building and k3d image
import through scripts/deploy-app.sh.

Verification:

The application was successfully deployed from a
fresh GitHub clone during rebuild testing.

Status: Resolved.

## Gap 4: Evidence Collection Portability

Problem:

The evidence collection script depended on the
cluster context, health endpoint, and Checkov environment.

Resolution:

Integrated evidence collection into the rebuild workflow,
documented prerequisites, and added automated evidence
validation.

Verification:

Evidence collection and validation succeeded during
school and personal VM rebuild testing.

Remaining limitation:

The automation retains environment-specific assumptions,
including the Team 4 cluster configuration and network.

Status: Partially resolved.

## Gap 5: Database Initialization and Optimization

Problem:

A newly created database does not contain the required
incident records or performance configuration.

Resolution:

Automated database seeding, index creation, and
database optimization during rebuild.

Verification:

50,000 incident records were created and the required
database index was verified.

Status: Resolved.

## Gap 6: Backup Deployment and Initialization

Problem:

A fresh environment requires MinIO deployment, backup
storage, credentials, and Restic repository initialization.

Resolution:

Created automated backup deployment and database
backup scripts.

Verification:

MinIO storage was bound and a Restic snapshot was
successfully created during rebuild testing.

Status: Resolved for backup creation.

Historical restoration is tracked separately in Gap 9.

## Gap 7: Shared VM Permissions and Isolation

Problem:

The university VM is shared with other teams and
administrative privileges are restricted.

Resolution:

Used the existing container infrastructure, explicit
Kubernetes contexts, Team 4 cluster configuration,
and confirmation-based teardown.

Ansible and OpenTofu were retained as infrastructure
reference material rather than executed on the shared VM.

Verification:

Team 4 cluster teardown succeeded while other team
clusters remained present.

Status: Mitigated.

## Gap 8: Helm Repository Connection Timeout

Problem:

A personal VM rebuild encountered a temporary Helm
repository connection timeout during monitoring deployment.

Resolution:

Recovered the monitoring deployment and added up to
three attempts for Helm repository registration,
with a five-second delay between failed attempts.

Verification:

Monitoring deployment succeeded after recovery.
The normal execution path succeeded with the updated
retry logic.

Remaining limitation:

Forced retry and failure-path testing remain outstanding.
Extended external outages may still interrupt rebuilds.

Status: Mitigated.

## Gap 9: Historical Data Preservation and Restoration

Problem:

Deleting the Kubernetes cluster also removes its
cluster-local persistent storage.

Resolution:

Preserved the original PostgreSQL dump and exported
the existing Restic repository outside the cluster.

Verification:

The exported Restic repository passed an integrity check.

Remaining limitation:

Historical database restoration has not been tested.
The automated rebuild creates fresh synthetic records
rather than restoring previous application data.

Status: Partially resolved.

## Gap 10: Independent Rebuild Verification

Problem:

Implementation testing does not replace independent
teammate QA or designated rebuild environment validation.

Resolution:

Documented the rebuild procedure, prerequisites,
expected results, and validation commands.

Verification:

Implementation rehearsals succeeded on the university
VM and personal RHEL VM.

Remaining limitation:

Independent teammate QA and separate designated
rebuild VM validation remain unconfirmed.

Status: Pending.

## Recorded Rebuild Results

| Metric | Recorded Result |
|---|---|
| University VM rehearsal date | December 6, 2026 |
| Automated rebuild duration | 172.643 seconds |
| Kubernetes nodes | 3 Ready |
| Flask replicas | 3 healthy |
| Database seed records | 50,000 |
| Prometheus targets | 10/10 UP |
| RBAC checks | 8/8 PASS |
| NetworkPolicy tests | 4/4 PASS |
| Critical image findings | 0 |
| Evidence validation | PASS |
| Database backup | PASS |
| Environment checkpoint | PASS |

## Remaining Actions

- Complete independent teammate QA.
- Verify designated rebuild environment requirements.
- Test historical database restoration.
- Test Helm retry and failure paths.
- Review remaining security findings.
- Obtain formal risk acceptance.
- Confirm course acceptance of the custom checkpoint
  and automated backup port-forward procedure.

## Supporting Documentation

- [Runbook](RUNBOOK.md)
- [Architecture](ARCHITECTURE.md)
- [Final QA Report](../../docs/qa-report-final.md)
- [Final Sprint Retrospective](../../docs/final-sprint-retrospective.md)
- [Security Evidence](evidence/)
- [Risk Register](risk-register.md)
