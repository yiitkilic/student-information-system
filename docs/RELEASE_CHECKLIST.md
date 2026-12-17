# Release and Submission Checklist

This checklist separates verified repository work from actions that still require the account owner, a classmate, the student's own computer, or the course instructor.

## Verified in GitHub

- [x] C++17 CLI with add, list, update, and delete operations.
- [x] PostgreSQL access through libpqxx 7.10.7.
- [x] Input validation, logging, exception handling, and transaction handling.
- [x] 12 input-validation checks.
- [x] 15 CLI parser checks.
- [x] 21 PostgreSQL integration checks.
- [x] Three CTest executables (48 assertions total).
- [x] Dockerfile with separate build/runtime stages.
- [x] PostgreSQL and application containers, private bridge network, and named volume.
- [x] Bash scripts for start, stop, reset, status, and publishing.
- [x] No Docker Compose file.
- [x] Docker smoke test checks that both containers use the configured private network.
- [x] Docker smoke test checks that PostgreSQL uses the configured named volume at `/var/lib/postgresql`.
- [x] Docker smoke test checks that `stop.sh` removes both containers and the project network while preserving the database volume.
- [x] README.md, INSTALL.md, MANUAL.md, LICENSE, .gitignore, and .env.example.
- [x] Main/develop/feature branch workflow and PR-based development.
- [x] 20+ meaningful commits: the main history contains 53 substantive single-parent commits after excluding four temporary `asdas` placeholder operations; merge commits were excluded from the count.
- [x] Twenty-one merged PRs: #2, #10–#26, #28, #31, and #33.
- [x] Eleven project-related issues opened: #1, #3–#9, #27, #29, and #32.
- [x] Guarded Docker Hub publication and GitHub release workflows merged.
- [x] Latest main-branch CI run #115 completed successfully on 18 December 2026 (Europe/Istanbul), for the current main commit at the time of verification: [run #115](https://github.com/yiitkilic/student-information-system/actions/runs/50180219936).
- [x] Docker Hub publication workflow [completed successfully on 18 December 2026 (Europe/Istanbul)](https://github.com/yiitkilic/student-information-system/actions/runs/50176259219) and pushed `v1.0` and `latest` tags.
- [x] GitHub v1.0 release workflow [completed successfully on 18 December 2026 (Europe/Istanbul)](https://github.com/yiitkilic/student-information-system/actions/runs/50178515239); it pulled both public Docker Hub tags without a Docker Hub login and created the `v1.0` release.
- [x] Student's WSL/Docker Desktop Docker lifecycle smoke test completed successfully on 18 December 2026. Output ended with `All Docker lifecycle and CLI smoke checks passed.`
- [ ] Final handoff ZIP reviewed after the latest documentation edits. The repository packaging script includes committed files only; add the presentation under a tracked `presentation/` directory before creating the ZIP if the slides must be part of the Blackboard archive.

## Activity requirements that are not verified complete

- [x] 5+ code reviews through self-review records. The 2 December snapshot recorded 19 self-authored review records. Six additional self-review records have since been submitted on PRs #28, #30, #31, and #33 (25 total); the assignment rubric counts self-review and makes peer review optional.
- [ ] Ten actual GitHub Wiki edits. A repository progress log or documentation commit is not a Wiki edit.
- [ ] Fifteen actual GitHub Projects board updates. A board exists, but 15 authentic item/status changes have not been verified.

## Docker Hub — verified complete

- [x] Public `sis-project-app` repository created.
- [x] `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` repository Actions secrets configured. The token remains private and is not committed.
- [x] The Docker Hub publication workflow successfully pushed `v1.0` and `latest` tags: [workflow run](https://github.com/yiitkilic/student-information-system/actions/runs/50176259219).
- [x] The release workflow successfully pulled both tags without logging in, verifying public access: [workflow run](https://github.com/yiitkilic/student-information-system/actions/runs/50178515239).
- [x] README.md contains the public Docker Hub repository link and exact `yiitkilic/sis-project-app` pull commands.

## Local WSL / Docker Desktop verification — completed 18 December 2026

The student ran the system on the local WSL/Docker Desktop environment. The app and database containers started, `./sis --help` worked, a manual add/list/update/delete cycle succeeded, and `bash tests/docker_smoke.sh` finished with:

```text
PASS: student data persists after stop/start
PASS: reset.sh removes the named volume
All Docker lifecycle and CLI smoke checks passed.
```

GitHub Actions also ran ShellCheck and the Docker lifecycle smoke test successfully. For PostgreSQL integration tests, follow INSTALL.md and use a disposable test database only.

## Final GitHub release — completed

- [x] Docker Hub public image tags verified by the [GitHub v1.0 release workflow](https://github.com/yiitkilic/student-information-system/actions/runs/50178515239).
- [x] Local WSL/Docker smoke test passed before release confirmation.
- [x] Git tag `v1.0` created and [GitHub release published](https://github.com/yiitkilic/student-information-system/releases/tag/v1.0).

## Final submission

- [ ] Review the handoff ZIP contents after final documentation changes.
- [ ] Confirm the instructor accepts the submission timing; the corrected 2026 schedule lists 18 December 2026 for Blackboard submission and 22–29 December 2026 for presentations.
- [ ] Upload the accepted ZIP to the correct Blackboard course dropbox.
- [ ] Send the instructor the repository link and any required presentation materials.

