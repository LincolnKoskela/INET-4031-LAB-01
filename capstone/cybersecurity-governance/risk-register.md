# Security Risk Register

Team 4 - The Technologist Masterz

Last updated: December 13, 2026

Likelihood and impact are scored from 1 (low) to 5 (high).

Risk score = Likelihood x Impact.

## Risk Register

| ID | Risk | Likelihood | Impact | Score | Owner | Treatment | Status |
|---|---|---:|---:|---:|---|---|---|
| R01 | Remaining 59 HIGH image vulnerabilities | 3 | 4 | 12 | Sam Whitfield | Review findings and apply available fixes | Open |
| R02 | Secrets potentially exposed in repository history | 3 | 5 | 15 | Sam Whitfield | Full-history Gitleaks scan completed with zero unresolved findings | Mitigated |
| R03 | Missing Flask liveness and readiness probes | 3 | 3 | 9 | Sam Whitfield | Implemented and validated health probes | Mitigated |
| R04 | Excessive Kubernetes permissions introduced by future changes | 2 | 5 | 10 | Sam Whitfield | Repeat RBAC checks after changes | Monitored |
| R05 | Unauthorized network access following policy changes | 2 | 5 | 10 | Sam Whitfield | Repeat NetworkPolicy tests | Monitored |
| R06 | Unreviewed changes introduced into production | 4 | 4 | 16 | Sam Whitfield | PROC-02 failed: most commits on main were pushed directly, not merged by PR. Apply branch protection to administrators too (no bypass) and re-run PROC-02 | Open |
| R07 | Outdated or incomplete compliance evidence | 3 | 4 | 12 | Elena Brandt | Automated timestamped evidence collection and validation | Mitigated |
| R08 | Application downtime caused by security remediation | 3 | 4 | 12 | Sam Whitfield | Validate rollout and health after remediation | Monitored |
| R09 | Manifest security misconfigurations | 3 | 4 | 12 | Sam Whitfield | Review scanner findings and remediate or document exceptions | Open |
| R10 | External repository failure interrupts automated rebuild | 3 | 4 | 12 | Sam Whitfield | Helm repository retry logic and documented recovery procedures | Mitigated |
| R11 | Historical application data lost during cluster deletion | 3 | 5 | 15 | Sam Whitfield | Preserve database dumps and Restic repository outside cluster | Partially mitigated |
| R12 | Incomplete independent QA or rebuild verification | 3 | 4 | 12 | Elena Brandt | Complete independent teammate testing and designated VM validation | Pending |

Existing risk scores represent the original assessment.
Residual risk scores require risk owner review.

Scores for R10 through R12 are preliminary assessments.
Risk owners for these entries were assigned on December 13, 2026.

## Risk Review

The image remediation reduced HIGH and CRITICAL findings
from 130 to 59, with zero remaining CRITICAL findings.

All eight RBAC checks and four NetworkPolicy tests matched
their expected results.

Full-history Gitleaks scanning reported zero unresolved
findings after four documented false-positive exceptions.

Automated evidence collection and validation succeeded.

The December 6 automated rebuild completed in 172.643
seconds and passed the environment checkpoint.

Remaining risks require review before final acceptance.

## Remaining Finding Triage

### Image Findings (R01)

The recorded remediation scan identified 57 HIGH findings
with no fixed version reported by Trivy.

Treatment: Monitor upstream security updates and review
findings when rebuilding the container image.

Two HIGH findings had reported fixes:

- jaraco.context: 6.1.0
- wheel: 0.46.2

Treatment: Evaluate dependency upgrades and compatibility
before applying further remediation.

### Configuration Findings (R09)

Seven HIGH configuration findings remained across PostgreSQL,
Nginx and Flask manifests in the recorded scan.

Treatment: Evaluate additional security context settings
and read-only filesystem compatibility.

Further remediation requires testing to avoid disrupting
application availability.

### External Dependencies (R10)

A temporary Helm repository timeout interrupted a personal
VM rebuild.

Monitoring deployment was recovered and retry logic added.

Treatment: Monitor external dependency availability and
test retry and failure-handling behavior.

### Historical Data Protection (R11)

Cluster deletion removes cluster-local persistent storage.

The original PostgreSQL dump and Restic repository were
preserved outside the cluster.

Treatment: Maintain external backups and validate historical
database restoration.

Automated rebuild currently creates fresh synthetic records.
Historical restoration remains untested.

### Independent Verification (R12)

Implementation testing and rebuild rehearsals were successful.

Treatment: Complete independent teammate QA and confirm
designated rebuild environment requirements.

## Risk Acceptance

Remaining security findings are proposed for deferred
remediation, subject to risk owner approval.

Mitigated risks remain subject to monitoring and review.

Formal risk acceptance has not been confirmed.

Risk owner approval: Pending

Approval date: Pending

## Supporting Evidence

- [Scanner Comparison](evidence/scanner-comparison.txt)
- [Gitleaks Triage](evidence/gitleaks-triage.md)
- [RBAC Checks](evidence/rbac-checks.txt)
- [NetworkPolicy Tests](evidence/netpol-tests.txt)
- [Control Matrix](controls.csv)
- [Rebuild Gap Log](REBUILD-GAPS.md)
- [Final QA Report](../../docs/qa-report-final.md)
