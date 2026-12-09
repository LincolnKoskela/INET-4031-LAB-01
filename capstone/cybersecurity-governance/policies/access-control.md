# Access Control Policy

## Purpose
Prevent unauthorized access to application resources.

## Scope
Kubernetes workloads, ServiceAccounts and network traffic.

## Requirements
- Workloads must use least-privilege permissions.
- Flask must use its dedicated ServiceAccount.
- Application accounts must not have unnecessary access to Secrets.
- Containers must run as non-root.
- Network traffic must be denied by default unless explicitly permitted.
- RBAC and NetworkPolicy checks must be repeated after changes.

## Responsibilities
Sam Whitfield maintains and verifies access controls.
Elena Brandt reviews supporting evidence.

## Related Controls
WL-01, WL-02, WL-03, WL-04, RB-01, RB-02,
NET-01, NET-02, NET-03

## Exceptions
Exceptions require documentation in the risk register
and approval from the risk owner.

## Review
Proposed review date: December 10, 2026.
