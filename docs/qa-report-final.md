# Cybersecurity and Governance QA Report

## Implementation Verification

| Test | Expected | Actual | Status |
|---|---|---|---|
| Control matrix | At least 15 controls | 17 controls documented | Pass |
| Image remediation | Reduce HIGH/CRITICAL findings | 130 reduced to 59 | Pass |
| Critical image findings | Zero | Zero | Pass |
| Manifest remediation | Before and after comparison | 53 reduced to 41 | Pass |
| Repository secrets | Zero unresolved findings | Four documented false positives; zero unresolved | Pass |
| RBAC | At least eight authorization checks | Eight matched expectations | Pass |
| NetworkPolicy | At least two blocked connections | Two blocked and two allowed as expected | Pass |
| Risk register | At least eight risks | Nine documented risks | Pass |
| Governance policies | Three policies | Three completed | Pass |
| Evidence automation | Under five minutes | 16.458 seconds | Pass |
| Application health | HTTP 200 | HTTP 200 | Pass |
| Branch protection | Required PR and CI checks | Not yet verified | Pending |
| Clean rebuild | Reproduce deployment and evidence | Not yet performed | Pending |

## Evidence

Evidence is located in capstone/cybersecurity-governance/evidence/.

- scanner-comparison.txt
- gitleaks-report.json
- gitleaks-triage.md
- rbac-checks.txt
- netpol-tests.txt
- manifest-remediation-verification.txt
- final-automation-verification.txt

## Outstanding Findings

59 HIGH image findings and seven HIGH configuration
findings remain documented for further treatment.

Risk owner approval remains pending.

## Independent QA

The results above reflect implementation testing.
Independent teammate verification remains pending.

Tester:
Date:
Independent results:
