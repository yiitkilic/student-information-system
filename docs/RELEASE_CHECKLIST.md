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
- [x] Twenty-one merged PRs: #2, #10–#26, #28, #31, and #33.
- [x] Eleven project-related issues opened: #1, #3–#9, #27, #29, and #32.
- [x] Guarded Docker Hub publication and GitHub release workflows merged.
- [x] Pull-request CI run #107 passed build, CTest, ShellCheck, Docker lifecycle/CLI smoke tests, ZIP creation, and artifact upload for PR #33. Main-branch run #108 was still in progress at the 17 December update.
- [x] Handoff archive prepared with source, slides, and speaking notes/Q&A.

## Activity requirements that are not verified complete

- [x] 5+ code reviews through self-review records. The 2 December snapshot recorded 19 self-authored review records. Six additional self-review records have since been submitted on PRs #28, #30, #31, and #33 (25 total); the assignment rubric counts self-review and makes peer review optional.
- [ ] Ten actual GitHub Wiki edits. The repository progress log does not count as Wiki activity.
- [ ] Fifteen actual GitHub Projects board updates. A board exists, but the requested item/status updates have not been verified.

## Docker Hub — account owner action

1. Create or use the Docker Hub account associated with the official school email.
2. Create a **public** repository named `sis-project-app`.
3. In GitHub, open Settings → Secrets and variables → Actions.
4. Add `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` (a write-capable Docker Hub access token). Do not share the token in chat or commit it to the repository.
5. Open Actions → Publish Docker Hub Image → Run workflow. Set the image tag to `v1.0`.
6. Verify that both `<username>/sis-project-app:v1.0` and `<username>/sis-project-app:latest` can be pulled while signed out.
7. Update the Docker Hub placeholder in README.md only after the public image has been verified.

## Local WSL / Docker Desktop verification — student computer

Run these commands on the student's own computer after setting a strong password in the ignored `.env` file:

```bash
cp .env.example .env
# Edit .env and set a strong POSTGRES_PASSWORD.
./scripts/start.sh
./scripts/start.sh
./scripts/status.sh
./sis --help
shellcheck scripts/*.sh tests/*.sh sis
bash tests/docker_smoke.sh
```

For PostgreSQL integration tests, follow INSTALL.md and use a disposable test database only. Do not use a database containing important data.

## Final GitHub release

Only after the public Docker Hub image has been verified and the local Docker smoke test has actually passed:

1. Open Actions → Create GitHub v1.0 Release from the `main` branch.
2. Set the release tag to `v1.0`.
3. Confirm the local WSL/Docker smoke test only if it was performed.
4. Check that the workflow succeeds and the GitHub release is visible.

The release workflow deliberately refuses to proceed without the public image tags and explicit local-test confirmation.

## Final submission

- [ ] Review the handoff ZIP contents.
- [ ] Confirm the instructor accepts a late submission; the corrected 2026 schedule lists 18 December 2026 for Blackboard submission and 22–29 December 2026 for presentations.
- [ ] Upload the accepted ZIP to the correct Blackboard course dropbox.
- [ ] Send the instructor the repository link and any required presentation materials.

