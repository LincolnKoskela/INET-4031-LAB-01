# Gitleaks Finding Triage

## Initial Scan

- 85 commits scanned
- Four generic-api-key findings
- Exit code: 1

## Investigation

All four findings originated from historical Trivy image reports.
Inspection confirmed that each flagged line contained the same
public GPG signing-key fingerprint used by the Python base image.

## Disposition

Classification: False positive.

The fingerprint is a public identifier, not an authentication
credential or private signing key.

Treatment: Four finding-specific exceptions in .gitleaksignore.
No repository-wide rule or directory exclusions were introduced.
