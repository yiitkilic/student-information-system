# Verified Project Progress Log

This log records work that is present in the repository or verifiable in GitHub. It does not count drafts as published Wiki edits or automated CI as a local-machine test. Self-review comments are distinguished from peer approvals; the supplied rubric counts self-review toward the 5+ code-review target and makes peer review optional.

## 1 December 2026 — Repository creation and initial setup

- Created the public GitHub repository at approximately 01:02 (Europe/Istanbul).
- Added the initial `README.md`, `LICENSE`, and `.gitignore`.
- Opened issue #1, “Initialize project structure”.
- By the end of the local calendar day, the repository history contained five raw commits; four of these were temporary placeholder-file operations, not meaningful feature-development commits.
- At the Week 1 cut-off (1 December, 23:59 Europe/Istanbul), there was one issue and no pull request. The repository tree contained only the three initial files.
- The Week 1 report is recorded in [WEEK1_ACTIVITY_REPORT.md](WEEK1_ACTIVITY_REPORT.md). It separates this cut-off from the work completed on the 2 December check-in day.

## 2 December 2026 — Project foundation, verification, release automation, and handoff

- Opened and merged PR #2 after the Week 1 cut-off; it introduced the C++17/PostgreSQL project foundation, Docker/Bash setup, initial tests, and CI pipeline.
- Opened the remaining project issues #3–#9 and established the `main`, `develop`, and `feature/*` development workflow.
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
- Merged PR #20 to update final activity counts.
- Merged PR #21 with the Week 1 activity report.
- Merged PR #22 to correct the project timeline to 2026 and align all recorded dates with Europe/Istanbul.
- Merged PR #23 to complete the Week 1 deliverable audit and PR #24 to clarify its activity snapshot.
- Verified three CTest executables: 12 input-validation checks, 15 CLI-parser checks, and 21 PostgreSQL integration checks (48 assertions total).
- Verified the main-branch GitHub Actions run #85: C++ configure/build, CTest, ShellCheck, Docker lifecycle/CLI smoke tests, ZIP creation, and artifact upload all succeeded.
- Prepared a handoff ZIP containing the project source, presentation slides, and Turkish speaking notes/Q&A.

## GitHub activity audit — 2 December 2026 (updated after PR #24)

- Merged pull requests: #2 and #10 through #24 (16 merged PRs), including the audit, branch-synchronization, Week 1 report, 2026 timeline, and report-audit follow-ups.
- Assignment issues created: #1 and #3 through #9 (8 issues).
- 18 PR review records are present, all authored by `yiitkilic` as self-review comments. This meets the assignment's 5+ code-review minimum because the supplied rubric explicitly allows self-review and makes peer review optional.
- Release-candidate commit before the documentation audit: `0311145b479f0bba80aaddc2e64034efd4a4b41f`.
- Main CI run #91: https://github.com/yiitkilic/student-information-system/actions/runs/46951209723
- Week 1 report CI run #93: https://github.com/yiitkilic/student-information-system/actions/runs/46952180841
- CI artifact ID: `15586606542`, uploaded 2 December 2026 and shown by GitHub as expiring 1 January 2027.
- Repository evidence: https://github.com/yiitkilic/student-information-system



## 11–17 December 2026 — Docker smoke-test verification

- Merged PR #26 with small readability improvements to `src/main.cpp`, `src/validator.cpp`, and `src/database.cpp`.
- Merged PR #28 to make the Docker smoke test check that both the PostgreSQL and application containers are attached to the configured private network. Its GitHub Actions run #101 passed.
- PR #30 was closed without merging because its volume assertion overlapped with the already-merged network-test change. The check was reapplied on the updated `main` branch in PR #31.
- Merged PR #31 to verify that the configured named volume is mounted into the PostgreSQL container at `/var/lib/postgresql`. GitHub Actions run #105 passed the full workflow.
- Merged PR #33 to verify that `stop.sh` removes both containers and the project network while preserving the named database volume. Its pull-request CI run #107 passed the full workflow.
- The merge-triggered `main` CI run #108 is still in progress at the time of this entry; it is not recorded as a pass.
- These changes add explicit checks for the Week 2 network, volume, and stop-container lifecycle requirements without changing the CRUD implementation.

## Activity snapshot — 17 December 2026

- 21 pull requests are merged: #2, #10–#26, #28, #31, and #33.
- 11 project-related issues have been opened: #1, #3–#9, #27, #29, and #32. Issues #27, #29, and #32 were closed through their completed pull requests.
- PR #30 was closed without merging and is not included in the merged-PR count.
- A main-branch history audit found 53 substantive single-parent commits after excluding four temporary `asdas` placeholder operations; merge commits were not counted. This exceeds the 20+ meaningful-commit requirement.
- The original 2 December activity snapshot above remains unchanged; it records the historical Week 1 check-in state.

## 18 December 2026 — Public image, local verification, and v1.0 release

- The Docker Hub publication workflow [completed successfully](https://github.com/yiitkilic/student-information-system/actions/runs/50176259219) on 18 December 2026 (Europe/Istanbul) and pushed `sis-project-app:v1.0` and `sis-project-app:latest`.
- The publication job validated the required Actions secrets, logged in to Docker Hub, and pushed both `sis-project-app:v1.0` and `sis-project-app:latest` under the namespace configured in `DOCKERHUB_USERNAME`.
- The GitHub v1.0 release workflow [completed successfully](https://github.com/yiitkilic/student-information-system/actions/runs/50178515239) on 18 December 2026 (Europe/Istanbul), verified both public Docker Hub tags without login, and created the `v1.0` Git tag and release.
- The release workflow pulled both image tags without a Docker Hub login and created the `v1.0` tag and public release: https://github.com/yiitkilic/student-information-system/releases/tag/v1.0
- The student ran the project locally in WSL/Docker Desktop. Startup, CLI help, and a manual add/list/update/delete cycle succeeded.
- The student's local `bash tests/docker_smoke.sh` run ended with `All Docker lifecycle and CLI smoke checks passed.` It verified data persistence after stop/start and that reset.sh removed the temporary named volume.
- Main-branch CI run #115 was successful on 18 December 2026 (Europe/Istanbul) for commit `5424e0b19b69d589d8615f20b17104efae54b343`: https://github.com/yiitkilic/student-information-system/actions/runs/50180219936

## Remaining items — not marked complete

- **GitHub Wiki:** Ten actual Wiki page edits have not been completed. Repository documentation is not a substitute for Wiki edits.
- **GitHub Projects:** Fifteen actual Project Board item/status updates have not been verified or completed.
- **Docker Hub namespace in README:** Completed 18 December 2026. README now links to `https://hub.docker.com/r/yiitkilic/sis-project-app` and uses the exact `yiitkilic/sis-project-app:v1.0` and `latest` pull commands.
- **Submission:** The Blackboard upload has not been performed.
- **Course schedule:** The corrected 2026 schedule lists 18 December 2026 for Blackboard submission and 22–29 December 2026 for presentations. The Week 1 report/check-in is dated 2 December 2026.

