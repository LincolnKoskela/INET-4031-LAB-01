# Cybersecurity and Governance Retrospective

## What Went Well

- Reduced image vulnerabilities by approximately 54.6%.
- Eliminated CRITICAL image vulnerabilities.
- Reduced manifest findings by approximately 22.6%.
- Verified least-privilege RBAC and network segmentation.
- Automated evidence collection in under 17 seconds.
- Maintained application availability after remediation.

## Challenges

- Restrictive file permissions initially prevented the
  non-root Flask container from starting.
- Saved deployment manifests differed from live settings.
- Gitleaks identified public signing-key fingerprints
  as potential API credentials.
- Checkov scan results depended on execution location.

## Lessons Learned

- Validate container permissions before deployment.
- Keep deployment manifests consistent with live settings.
- Investigate scanner findings before classifying risks.
- Use narrowly scoped exceptions for verified false positives.
- Automate evidence collection to improve reproducibility.
- Review security reports before committing them.

## Shared VM Considerations

Changes were scoped to the existing application environment.
Security tools were operated without sudo.
Infrastructure configuration was scanned without applying
Terraform or Ansible changes.

## Future Improvements

- Address remaining HIGH vulnerability findings.
- Evaluate additional workload hardening.
- Verify branch protection and required CI checks.
- Complete independent QA and clean rebuild testing.
- Obtain formal risk owner approval.
