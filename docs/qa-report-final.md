# Final Cybersecurity and Governance QA Report

**Team:** Team 4 - The Technologist Masterz  
**Application:** Incident Tracking Application  
**Updated:** December 10, 2026

## 1. Security Implementation Testing

Security testing was performed to evaluate the effectiveness of the cybersecurity controls implemented throughout the project. This included reviewing container images, Kubernetes manifests, repository secrets, access controls, network policies, and governance documentation.

The following table summarizes the expected results and the actual results obtained during testing.

| **Test**                | **Expected**                     | **Actual**                                        | **Status** |
| ----------------------- | -------------------------------- | ------------------------------------------------- | ---------- |
| Control matrix          | At least 15 controls             | 17 documented                                     | PASS       |
| Image remediation       | Reduce HIGH/CRITICAL findings    | 130 reduced to 59                                 | PASS       |
| Critical image findings | Zero                             | Zero                                              | PASS       |
| Manifest remediation    | Reduce findings                  | 53 reduced to 41                                  | PASS       |
| Checkov remediation     | Reduce failed checks             | 67 reduced to 55                                  | PASS       |
| kube-score remediation  | Reduce critical findings         | 27 reduced to 25                                  | PASS       |
| Repository secrets      | Zero unresolved findings         | Four documented false positives; zero unresolved | PASS       |
| RBAC authorization      | Eight successful checks          | 8/8 matched expectations                          | PASS       |
| NetworkPolicy isolation | At least two blocked connections | Two blocked and two allowed                       | PASS       |
| Risk register           | At least eight risks             | Nine documented                                   | PASS       |
| Governance policies     | Three policies                   | Three documented                                  | PASS       |
| Evidence automation     | Under five minutes               | 16.458 seconds                                    | PASS       |

The results show that the project successfully met the documented security testing expectations. Several security findings were reduced, and the access control and network policy tests matched their expected results.

Although the remediation tests passed, this does not mean that every security finding was eliminated. The remaining findings are documented in Section 6 for further review.

## 2. Infrastructure and Application Testing

Infrastructure and application testing focused on verifying that the Kubernetes environment, application, database, persistent storage, and monitoring systems were functioning as expected.

| **Test**               | **Expected**                   | **Actual**                  | **Status** |
| ---------------------- | ------------------------------ | --------------------------- | ---------- |
| Kubernetes nodes       | Three Ready nodes              | Three Ready                 | PASS       |
| Flask deployment       | Three healthy replicas         | Three healthy               | PASS       |
| Persistent storage     | Database and backup PVCs Bound | Both Bound                  | PASS       |
| Application health     | HTTP 200                       | HTTP 200                    | PASS       |
| GET incidents          | Return existing records        | Records returned            | PASS       |
| POST incident          | Create incident successfully   | HTTP 201                    | PASS       |
| Database persistence   | Created incident stored        | SQL query confirmed record  | PASS       |
| Database seeding       | 50,000 records                 | 50,000 records              | PASS       |
| Database optimization  | Required index present         | Index verified              | PASS       |
| Prometheus monitoring  | Healthy scrape targets         | 10/10 UP                    | PASS       |
| Flask monitoring       | All three replicas monitored   | 3/3 monitored               | PASS       |
| Database backup        | Successful Restic snapshot     | Snapshot created            | PASS       |
| Environment checkpoint | Successful validation          | PASS                        | PASS       |

These tests demonstrate that the application was able to respond to requests, create and store incident records, and maintain database persistence. The infrastructure checks also confirmed that the Kubernetes nodes, Flask replicas, persistent storage, and monitoring targets were healthy during testing.

The database seeding and index verification provided additional confirmation that the database was configured and populated as expected. A Restic snapshot was also successfully created, demonstrating that the backup process was functioning during the test.

## 3. Automated Rebuild Testing

Automated rebuild testing was performed to determine whether Team 4's environment could be removed and recreated successfully. An important part of this test was making sure that removing Team 4's environment did not affect the other teams sharing the VM.

| **Test**                    | **Expected**                                 | **Actual**                    | **Status** |
| --------------------------- | -------------------------------------------- | ----------------------------- | ---------- |
| Environment teardown        | Remove Team 4 cluster                        | Cluster removed               | PASS       |
| Shared VM isolation         | Preserve other team clusters                 | Other clusters preserved      | PASS       |
| Fresh GitHub clone          | Retrieve implementation                      | Clone successful              | PASS       |
| Automated rebuild           | Complete within 600 seconds                  | 172.643 seconds on December 6 | PASS       |
| Post-rebuild checkpoint     | Healthy environment                          | PASS                          | PASS       |
| Post-rebuild application    | Functional GET and POST                      | Successful                    | PASS       |
| Post-rebuild security       | Required controls validated                  | PASS                          | PASS       |
| Post-rebuild backup         | Restic snapshot created                      | Successful                    | PASS       |
| Local VM rebuild            | Reproduce environment                        | Successful rebuild recorded   | PASS       |
| Helm repository reliability | Monitoring deploys successfully              | Temporary timeout encountered | ISSUE      |
| Helm retry normal path      | Deploy successfully with retry logic present | Successful                    | PASS       |
| Helm retry failure path     | Recover from temporary repository failure    | Not independently tested      | PENDING    |
| Historical data restoration | Restore and validate previous records        | Not tested                    | PENDING    |

The rebuild testing demonstrated that the environment could be recreated from a fresh GitHub clone within the expected 600-second limit. The other teams' clusters were also preserved during Team 4's environment teardown.

The post-rebuild tests verified application functionality, security controls, and backup creation. However, historical database restoration and the Helm retry failure path still require additional testing.

## 4. Rebuild Rehearsal Results

The December 6 school VM rehearsal successfully rebuilt the application from a fresh GitHub clone in 172.643 seconds.

After the rebuild, the environment passed the health checkpoint, application functionality checks, security validation, monitoring checks, and database backup verification. These results provided evidence that the deployment process could recreate the main application components and supporting infrastructure.

A subsequent personal VM rebuild also succeeded, providing another successful rebuild result.

During another local rehearsal, a temporary Helm repository timeout interrupted the monitoring deployment. The deployment was eventually recovered, and retry logic was added to improve reliability when encountering temporary repository issues.

The normal execution path was successfully tested after the change. However, forced retry and failure-path testing remain outstanding. Additional testing is needed to verify how the deployment process responds if the retry attempts also fail.

## 5. Supporting Evidence

Supporting evidence for the security and infrastructure testing is stored in
vulnerability database updates, and execution environments.
