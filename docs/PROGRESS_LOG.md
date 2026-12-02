# Verified Project Progress Log

This log records work that is present in the repository or verifiable in GitHub. It does not count drafts as published Wiki edits, automated CI as a local-machine test, or self-review comments as peer approvals.

## 1 December 2026 — Core project foundation

- Established the `main`, `develop`, and `feature/*` workflow.
- Created GitHub issues and phase milestones for setup, Docker/Bash, and application/testing.
- Implemented the C++17 CLI, PostgreSQL/libpqxx data layer, validators, logger, CRUD operations, and transaction handling.
- Added the Dockerfile, PostgreSQL/app container scripts, private network, named volume, and ShellCheck-compliant Bash operations.
- Added unit/integration tests and the initial GitHub Actions pipeline.
- Merged PR #2 into `develop`.

## 2 December 2026 — Verification, release automation, and handoff

- Merged PR #10 with the timed presentation demo script, Q&A, release checklist, and updated user manual.
- Merged PR #11 with negative CLI smoke tests for invalid IDs, invalid email, missing required fields, duplicate options, and duplicate email insertion.
- Merged PR #12 with the safe Blackboard ZIP packaging script and CI artifact upload.
- Merged PR #13 with PostgreSQL CHECK-constraint integration tests.
- Merged PR #14 by extracting CLI parsing into its own module and adding independent parser tests.
- Merged PR #15 with the secret-safe Docker Hub publishing workflow.
- Merged PR #16 to promote the release candidate from `develop` to `main`.
- Merged PR #17 with the guarded GitHub v1.0 release workflow.
- Merged PR #18 with the final audit and corrected release checklist.
- Merged PR #19 to synchronize the release updates from `main` back into `develop`.
- Verified three CTest executables: 12 input-validation checks, 15 CLI-parser checks, and 21 PostgreSQL integration checks (48 assertions total).
- Verified the main-branch GitHub Actions run #85: C++ configure/build, CTest, ShellCheck, Docker lifecycle/CLI smoke tests, ZIP creation, and artifact upload all succeeded.
- Prepared a handoff ZIP containing the project source, presentation slides, and Turkish speaking notes/Q&A.

## GitHub activity audit — 2 December 2026 (updated after PR #19 and PR #20)

- Merged pull requests: #2 and #10 through #20 (12 merged PRs), including the audit and branch-synchronization follow-ups.
- Assignment issues created: #1 and #3 through #9 (8 issues).
- PR review records: 13. All 13 are `COMMENTED` records authored by `yiitkilic`; they are self-review comments, not independent teammate reviews or approvals.
- Release-candidate commit before the documentation audit: `0311145b479f0bba80aaddc2e64034efd4a4b41f`.
- Main CI run #85: https://github.com/yiitkilic/student-information-system/actions/runs/46845709876
- CI artifact ID: `15586606542`, uploaded 2 December 2026 and shown by GitHub as expiring 1 January 2027.
- Repository evidence: https://github.com/yiitkilic/student-information-system

## Outstanding items — do not mark these complete yet

- **Docker Hub:** The public `sis-project-app` image has not been verified. The account owner must create/use the public repository, configure the two Actions secrets, run the publish workflow, and verify unauthenticated pulls.
- **Local verification:** The final installation and Docker smoke test has not been run on the student's own WSL/Docker Desktop machine. A green CI Docker test is not a substitute for this.
- **GitHub Wiki:** The actual Wiki requirement is not complete. A repository progress file is not a Wiki edit.
- **GitHub Projects:** The actual Project board update target is not complete. The board exists, but 15 authentic status/item updates have not been verified.
- **Peer reviews:** The 13 self-authored review comments do not establish the requested independent peer-review activity. A real classmate/collaborator must review the work if the rubric requires peer reviews.
- **Release:** The guarded `v1.0` workflow is merged, but the Git tag and GitHub release have deliberately not been created. The workflow requires public Docker Hub tags and explicit confirmation of the local WSL/Docker smoke test.
- **Submission:** The Blackboard upload has not been performed.
- **Instructor approval:** The supplied project guideline lists 18 December 2025 as the Blackboard deadline and 22–29 December 2025 as the presentation window. These dates are past as of 2 December 2026, so late-submission acceptance must be confirmed with the instructor.

