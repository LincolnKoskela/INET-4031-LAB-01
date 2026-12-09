# Final Sprint Retrospective

**Team:** Team 4 — The Technologist Masterz
**Track:** Cybersecurity Governance and Compliance
**Application:** Incident Tracking Application
**Sprint:** Final Capstone Sprint

## Sprint Overview

The final sprint focused on improving the security,
reliability, and reproducibility of our Incident Tracking
Application. Our goal was to implement cybersecurity
controls while maintaining application functionality and
automating the deployment and validation process.

## What Went Well

- Reduced HIGH and CRITICAL container image vulnerabilities
  from 130 to 59, a reduction of approximately 54.6%.
- Reduced CRITICAL container image vulnerabilities from
  one to zero in the recorded remediation results.
- Reduced Trivy manifest findings from 53 to 41.
- Implemented least-privilege RBAC and network segmentation.
- Passed all eight RBAC authorization checks.
- Passed all four network isolation tests.
- Maintained application functionality after security
  remediation.
- Automated cybersecurity evidence collection.
- Successfully rebuilt the environment from a fresh
  GitHub clone.
- Completed a successful automated rebuild in approximately
  173 seconds during the December 6 rehearsal.
- Integrated database seeding, monitoring, backup creation,
  and security validation into the rebuild workflow.

## What Could Have Gone Better

Several technical challenges occurred during implementation.

Restrictive file permissions initially prevented the
non-root Flask container from starting. This required
additional troubleshooting and container configuration
changes.

Differences between saved Kubernetes manifests and live
deployment configurations created additional work when
attempting to reproduce the environment.

Gitleaks identified public signing-key fingerprints as
potential credentials. These findings required investigation
before they could be classified as false positives.

Checkov results also depended on the location from which
the scans were executed.

During a local rebuild rehearsal, a temporary Helm
repository connection failure interrupted the automated
deployment. Retry logic was subsequently added to improve
the reliability of the monitoring deployment.

Documentation and evidence organization could also have
been addressed earlier in the project instead of being
concentrated toward the end of the final sprint.

## Lessons Learned

- Security changes should be tested against application
  functionality before being considered complete.
- Version-controlled manifests should remain consistent
  with deployed configurations.
- Scanner findings require investigation and should not
  automatically be treated as confirmed vulnerabilities.
- Automated validation improves consistency and reduces
  manual configuration errors.
- External dependencies can affect deployment reliability.
- Rebuild testing helps identify undocumented dependencies
  and configuration gaps.
- Security evidence should be reviewed for sensitive
  information before being committed to GitHub.

## Process Improvements

For future projects, the team should introduce a formal
definition of done for each implementation task.

A task should not be considered complete until:

1. Implementation changes are committed.
2. Application functionality is verified.
3. Relevant security controls are tested.
4. Supporting documentation is updated.
5. Evidence is collected and reviewed.
6. Changes receive appropriate peer review.

This process would reduce documentation gaps and improve
the ability of another team member to reproduce the
implementation.

## Final Sprint Results

| Metric | Result |
|---|---|
| HIGH and CRITICAL image vulnerabilities | 130 to 59 |
| CRITICAL image vulnerabilities | 1 to 0 |
| Trivy manifest findings | 53 to 41 |
| Checkov manifest failed checks | 67 to 55 |
| kube-score critical findings | 27 to 25 |
| RBAC authorization | 8/8 PASS |
| Network isolation | 4/4 PASS |
| Database seed records | 50,000 |
| Prometheus monitoring targets | 10/10 UP |
| Automated database backup | PASS |
| Security evidence validation | PASS |
| Environment checkpoint | PASS |
| December 6 automated rebuild | 172.643 seconds |

These results represent recorded implementation and
rehearsal measurements. Future scanner results and rebuild
times may vary.

## Remaining Improvements

- Address remaining HIGH vulnerability findings.
- Review outstanding Checkov and kube-score findings.
- Obtain formal risk owner approval where required.
- Verify independent QA and peer review completion.
- Verify branch protection and required CI checks.
- Test historical database restoration.
- Continue improving rebuild reliability.
- Verify compliance with all shared VM operating rules.

## Supporting Documentation

- [Cybersecurity Retrospective](../capstone/cybersecurity-governance/RETROSPECTIVE.md)
- [Final QA Report](qa-report-final.md)
- [Rebuild Gaps](../capstone/cybersecurity-governance/REBUILD-GAPS.md)
- [Control Matrix](../capstone/cybersecurity-governance/controls.csv)
- [Risk Register](../capstone/cybersecurity-governance/risk-register.md)
- [Security Evidence](../capstone/cybersecurity-governance/evidence/)

## Conclusion

The final sprint demonstrated that cybersecurity controls
can be integrated into an existing application without
preventing normal application operations.

The project also demonstrated the value of version control,
automated deployment, security testing, monitoring, and
documented recovery procedures. Although additional security
and process improvements remain, the implementation provides
a reproducible foundation for future development.
