# Final Cybersecurity and Governance QA Report

**Team:** Team 4 - The Technologist Masterz
**Application:** Incident Tracking Application
**Updated:** December 9, 2026

## 1. Security Implementation Testing

| Test | Expected | Actual | Status |
|---|---|---|---|
| Control matrix | At least 15 controls | 17 documented | PASS |
| Image remediation | Reduce HIGH/CRITICAL findings | 130 reduced to 59 | PASS |
| Critical image findings | Zero | Zero | PASS |
| Manifest remediation | Reduce findings | 53 reduced to 41 | PASS |
| Checkov remediation | Reduce failed checks | 67 reduced to 55 | PASS |
| kube-score remediation | Reduce critical findings | 27 reduced to 25 | PASS |
| Repository secrets | Zero unresolved findings | Four documented false positives; zero unresolved | PASS |
| RBAC authorization | Eight successful checks | 8/8 matched expectations | PASS |
| NetworkPolicy isolation | At least two blocked connections | Two blocked and two allowed | PASS |
| Risk register | At least eight risks | Nine documented | PASS |
| Governance policies | Three policies | Three documented | PASS |
| Evidence automation | Under five minutes | 16.458 seconds | PASS |

## 2. Infrastructure and Application Testing

| Test | Expected | Actual | Status |
|---|---|---|---|
| Kubernetes nodes | Three Ready nodes | Three Ready | PASS |
| Flask deployment | Three healthy replicas | Three healthy | PASS |
| Persistent storage | Database and backup PVCs Bound | Both Bound | PASS |
| Application health | HTTP 200 | HTTP 200 | PASS |
| GET incidents | Return existing records | Records returned | PASS |
| POST incident | Create incident successfully | HTTP 201 | PASS |
| Database persistence | Created incident stored | SQL query confirmed record | PASS |
| Database seeding | 50,000 records | 50,000 records | PASS |
| Database optimization | Required index present | Index verified | PASS |
| Prometheus monitoring | Healthy scrape targets | 10/10 UP | PASS |
| Flask monitoring | All three replicas monitored | 3/3 monitored | PASS |
| Database backup | Successful Restic snapshot | Snapshot created | PASS |
| Environment checkpoint | Successful validation | PASS | PASS |

## 3. Automated Rebuild Testing

| Test | Expected | Actual | Status |
|---|---|---|---|
| Environment teardown | Remove Team 4 cluster | Cluster removed | PASS |
| Shared VM isolation | Preserve other team clusters | Other clusters preserved | PASS |
| Fresh GitHub clone | Retrieve implementation | Clone successful | PASS |
| Automated rebuild | Complete within 600 seconds | 172.643 seconds on December 6 | PASS |
| Post-rebuild checkpoint | Healthy environment | PASS | PASS |
| Post-rebuild application | Functional GET and POST | Successful | PASS |
| Post-rebuild security | Required controls validated | PASS | PASS |
| Post-rebuild backup | Restic snapshot created | Successful | PASS |
| Local VM rebuild | Reproduce environment | Successful rebuild recorded | PASS |
| Helm repository reliability | Monitoring deploys successfully | Temporary timeout encountered | ISSUE |
| Helm retry normal path | Deploy successfully with retry logic present | Successful | PASS |
| Helm retry failure path | Recover from temporary repository failure | Not independently tested | PENDING |
| Historical data restoration | Restore and validate previous records | Not tested | PENDING |

## 4. Rebuild Rehearsal Results

The December 6 school VM rehearsal successfully rebuilt
the application from a fresh GitHub clone in 172.643 seconds.

The rebuilt environment passed the health checkpoint,
application functionality checks, security validation,
monitoring checks, and database backup verification.

A subsequent personal VM rebuild also succeeded.

During another local rehearsal, a temporary Helm repository
timeout interrupted monitoring deployment. The deployment
was recovered and retry logic was added to improve reliability.

The normal execution path was tested successfully after
the change. Forced retry and failure-path testing remain
outstanding.

## 5. Supporting Evidence

Evidence is located in:

capstone/cybersecurity-governance/evidence/

- scanner-comparison.txt
- trivy-image-before.json
- trivy-image-after.json
- gitleaks-report.json
- gitleaks-triage.md
- rbac-checks.txt
- netpol-tests.txt
- manifest-remediation-verification.txt
- final-automation-verification.txt

Additional timestamped reports and rebuild logs were
generated during rehearsal testing.

## 6. Outstanding Findings

- The recorded remediation baseline contains 59 remaining
  HIGH image findings and seven HIGH configuration findings.
- Remaining Checkov and kube-score findings require review.
- Formal risk owner approval remains pending.
- Historical database restoration remains untested.
- Helm retry failure-path testing remains outstanding.
- Branch protection and required CI checks require verification.
- Course acceptance of the custom checkpoint and automated
  backup port-forward procedure remains unconfirmed.

## 7. Independent QA and Process Verification

| Requirement | Status |
|---|---|
| Implementation testing | Completed |
| Automated rebuild rehearsal | Completed |
| Independent teammate QA | Pending verification |
| Required pull request approval | Pending verification |
| Branch protection and CI enforcement | Pending verification |
| Separate designated rebuild VM validation | Pending verification |
| Formal risk acceptance | Pending |

Independent tester: Pending

Independent test date: Pending

Independent results: Pending

## 8. Conclusion

Recorded implementation testing demonstrates that the
application remains functional following cybersecurity
remediation and can be rebuilt through automated deployment.

Security controls, monitoring, database backups, and evidence
collection were successfully validated during rehearsal testing.

This report documents implementation testing and does not
represent completed independent QA or formal risk acceptance.

Recorded results may vary with scanner versions,
vulnerability database updates, and execution environments.
