# Verified Project Progress Log

This log records actual repository work and current status. It is a repository document, not a substitute for the assignment's separate requirement to make weekly GitHub Wiki edits.

## 1 December 2026 — Core project foundation

- Established the `main`, `develop`, and `feature/*` workflow.
- Created GitHub issues and phase milestones for setup, Docker/Bash, and application/testing.
- Implemented the C++17 CLI, PostgreSQL/libpqxx data layer, validators, logger, and CRUD/transaction handling.
- Added the Dockerfile, PostgreSQL/app container scripts, private network, named volume, and ShellCheck-compliant Bash operations.
- Added unit/integration tests and the initial GitHub Actions pipeline.
- Merged PR #2 into `develop`; the foundational change contained 20 commits.

## 2 December 2026 — Verification and submission improvements

- Merged PR #10 with a timed presentation demo script, Q&A, release checklist, and updated user manual.
- Merged PR #11 with negative CLI smoke tests for zero IDs, invalid email, missing required fields, duplicate options, and duplicate email insertion.
- Merged PR #12 with a safe Blackboard ZIP packaging script and CI artifact upload.
- Merged PR #13 with PostgreSQL CHECK-constraint integration tests for zero and negative IDs.
- Merged PR #14 by extracting CLI parsing into its own module and adding independent parser tests.
- Merged PR #15 with the secret-safe Docker Hub publishing workflow and updated test/progress documentation.
- Verified three CTest executables: 12 input-validation checks, 15 CLI-parser checks, and 21 PostgreSQL integration checks (48 assertions total).
- Verified CI build, CTest, ShellCheck, Docker lifecycle smoke tests, and Blackboard ZIP artifact creation/upload.

## Current GitHub workflow evidence

- Pull requests merged: #2 and #10 through #15 (7 meaningful PRs).
- Issues opened for the assignment: #1 and #3 through #9 (8 issues in total).
- 12 PR review records are present; these are self-review comments, not independent teammate approvals.
- See the [repository pull requests](https://github.com/yiitkilic/student-information-system/pulls), [issues](https://github.com/yiitkilic/student-information-system/issues), and [Actions runs](https://github.com/yiitkilic/student-information-system/actions) for the live evidence.

## Remaining account- or course-owner actions

- Publish the public Docker Hub image under the required school-account namespace with `v1.0` and `latest` tags.
- Confirm unauthenticated pull access and add the real image URL to README.md.
- Complete the required Wiki edits and GitHub Projects board updates in the actual Wiki/Projects interfaces. This log does not count as those edits.
- Run the installation and Docker smoke test on the student's own WSL/Docker Desktop environment.
- Create the final release/tag `v1.0` after image publication and local verification.
- Confirm with the instructor whether a late submission is accepted, because the supplied 2025 due dates have passed.


## Release automation added

- Added `Create GitHub v1.0 Release` as a manual GitHub Actions workflow in PR #17 (pending merge at the time of this log update). It refuses to create a release unless the public Docker Hub versioned and latest tags can be pulled and the account owner explicitly confirms the WSL/Docker Desktop smoke test.
- The workflow creates a non-overwriting Git tag and GitHub release on `main`.
