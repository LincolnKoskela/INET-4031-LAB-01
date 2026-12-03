# Final QA Report - Cybersecurity and Governance

## Test Case 1: Security Control Matrix

Objective:
Verify that the control matrix documents the required
security controls and provides supporting evidence.

Test Steps:
1. Open controls.csv.
2. Count the documented controls.
3. Verify all six security areas are covered.
4. Verify each control has an ID, description,
   status, and evidence path.
5. Confirm each evidence file supports its status.

Expected Result:
At least 15 controls are documented with valid
statuses and supporting evidence.

Actual Result: Pending
Status: Not Tested
Tester: TBD

## Test Case 2: Image and Manifest Scanning

Objective:
Verify that container images and Kubernetes manifests
are scanned for vulnerabilities and misconfigurations.

Test Steps:
1. Scan the Flask image using Trivy.
2. Scan Kubernetes manifests using Trivy, kube-score,
   and Checkov.
3. Save the initial scan reports.
4. Review and remediate identified vulnerabilities.
5. Rescan the image and compare results.
6. Verify remaining CRITICAL findings are documented
   in the risk register.

Expected Result:
HIGH and CRITICAL vulnerability counts are reduced
by at least one finding, or justification is provided
explaining why none could be fixed. Scan reports
are saved as supporting evidence.

Actual Result: Pending
Status: Not Tested
Tester: TBD

## Test Case 3: Secrets Scanning

Objective:
Verify that the repository contains no unresolved
exposed secrets.

Test Steps:
1. Run Gitleaks against the full Git history.
2. Save the redacted scan report.
3. Review all identified findings.
4. Verify exposed secrets are rotated or removed.
5. Verify false positives are documented.

Expected Result:
Zero unresolved secrets findings and a saved
redacted Gitleaks report.

Actual Result: Pending
Status: Not Tested
Tester: TBD


## Test Case 4: RBAC and NetworkPolicy Verification

Objective:
Verify that Kubernetes access controls and network
policies enforce the intended security restrictions.

Test Steps:
1. Document expected results before testing.
2. Perform at least 8 RBAC permission checks.
3. Test the flask-app ServiceAccount and one
   additional identity.
4. Perform at least 2 network connection tests
   that should be blocked by the default-deny policy.
5. Compare expected and actual results.
6. Save RBAC and NetworkPolicy test evidence.

Expected Result:
All permission checks and network tests match
the documented expected results.

Actual Result: Pending
Status: Not Tested
Tester: TBD


## Test Case 5: Governance and Evidence Collection

Objective:
Verify that governance documentation is complete
and security evidence collection is repeatable.

Test Steps:
1. Review the risk register for at least 8 risks.
2. Verify each risk includes likelihood, impact,
   score, owner, and treatment.
3. Verify at least 3 one-page security policies exist.
4. Execute the evidence collection script.
5. Verify scan reports are saved in a timestamped
   evidence directory.
6. Measure the script execution time.

Expected Result:
The risk register and security policies meet all
requirements. The evidence collection script
successfully generates reports in under 5 minutes.

Actual Result: Pending
Status: Not Tested
Tester: TBD
