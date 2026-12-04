# Security Risk Register

Likelihood and impact are scored from 1 (low) to 5 (high).
Risk score = Likelihood x Impact.

| ID | Risk | Likelihood | Impact | Score | Owner | Treatment |
|---|---|---:|---:|---:|---|---|
| R01 | Remaining 59 HIGH image vulnerabilities | 3 | 4 | 12 | Sam Whitfield | Review findings and apply available fixes |
| R02 | Secrets potentially exposed in repository history | 3 | 5 | 15 | Sam Whitfield | Complete full-history Gitleaks scan |
| R03 | Missing Flask liveness and readiness probes | 3 | 3 | 9 | Sam Whitfield | Implement and validate health probes |
| R04 | Excessive Kubernetes permissions introduced by future changes | 2 | 5 | 10 | Sam Whitfield | Repeat RBAC checks after changes |
| R05 | Unauthorized network access following policy changes | 2 | 5 | 10 | Sam Whitfield | Repeat NetworkPolicy tests |
| R06 | Unreviewed changes introduced into production | 3 | 4 | 12 | Sam Whitfield | Verify branch protection and required CI checks |
| R07 | Outdated or incomplete compliance evidence | 3 | 4 | 12 | Elena Brandt | Automate timestamped evidence collection |
| R08 | Application downtime caused by security remediation | 3 | 4 | 12 | Sam Whitfield | Validate rollout and health after remediation |
| R09 | Manifest security misconfigurations | 3 | 4 | 12 | Sam Whitfield | Review scanner findings and remediate or document exceptions |

## Risk Review

The image remediation reduced HIGH and CRITICAL findings
from 130 to 59, with zero remaining CRITICAL findings.

RBAC and NetworkPolicy tests matched their expected results.

Remaining risks require review before final acceptance.
Risk acceptance must be documented and approved by the
appropriate risk owner.

## Remaining Finding Triage

### Image Findings (R01)

57 HIGH findings have no fixed version reported by Trivy.

Treatment: Monitor upstream security updates and review
findings when rebuilding the container image.

Two HIGH findings have reported fixes:
- jaraco.context: 6.1.0
- wheel: 0.46.2

Treatment: Evaluate dependency upgrades and compatibility
before applying further remediation.

### Configuration Findings (R09)

Seven HIGH configuration findings remain across PostgreSQL,
Nginx and Flask manifests.

Treatment: Evaluate additional security context settings
and read-only filesystem compatibility.

Further remediation requires testing to avoid disrupting
application availability.

### Risk Acceptance

Remaining findings are proposed for deferred remediation.
Formal risk acceptance requires risk owner approval.
