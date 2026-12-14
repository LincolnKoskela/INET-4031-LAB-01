# Change and Evidence Management Policy

## Purpose
Ensure changes are reviewed and security compliance
can be demonstrated through reproducible evidence.

## Scope
Application code, deployment configurations and security evidence.

## Requirements
- Changes must be tracked through version control.
- Changes to the main branch must follow the pull request process.
- Required CI checks must pass before merging.
- Repository history must be scanned for exposed secrets.
- Security evidence must be timestamped and reproducible.
- Evidence must not contain exposed credentials.

## Responsibilities
Sam Whitfield (Platform Team lead) owns this policy and approves changes.
Elena Brandt (Compliance Officer) reviews compliance evidence.
All engineers and Scrum team members must follow it.

## How Compliance Is Checked
- REP-01: gitleaks full-history scan (`evidence/gitleaks-report.json`)
- PROC-01: `collect-evidence.sh` writes a timestamped evidence folder
- PROC-02: PR history check (`evidence/proc-02-change-review.txt`)

Current status: PROC-02 is **Fail**. Main is a protected branch, but
the repository owner can still push directly without a pull request.
This is tracked as R06 in the risk register until protection also
applies to administrators.

## Exceptions
Exceptions require documentation in the risk register
and approval from the risk owner.

## Review
Last reviewed: December 13, 2026.
Next review: after protection applies to administrators, or by March 2027.
