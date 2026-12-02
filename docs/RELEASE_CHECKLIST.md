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
- [x] README.md, INSTALL.md, MANUAL.md, LICENSE, .gitignore, and .env.example.
- [x] Main/develop/feature branch workflow and PR-based development.
- [x] Twelve merged PRs: #2 and #10–#20 (includes the final audit and branch-synchronization follow-ups).
- [x] Eight assignment issues: #1 and #3–#9.
- [x] Guarded Docker Hub publication and GitHub release workflows merged.
- [x] Main-branch CI run #85 passed build, CTest, ShellCheck, Docker smoke tests, and ZIP artifact upload.
- [x] Handoff archive prepared with source, slides, and speaking notes/Q&A.

## Activity requirements that are not verified complete

- [ ] Five independent peer reviews, if required by the rubric. The 13 existing review records are self-authored `COMMENTED` reviews and are not peer approvals.
- [ ] Ten actual GitHub Wiki edits. The repository progress log does not count as Wiki activity.
- [ ] Fifteen actual GitHub Projects board updates. A board exists, but the requested item/status updates have not been verified.
- [ ] Check the instructor's exact activity-counting rules before claiming any requirement is met.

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
- [ ] Confirm the instructor accepts a late submission; the supplied guideline's 18 December 2025 Blackboard deadline and 22–29 December 2025 presentation window have passed as of 2 December 2026.
- [ ] Upload the accepted ZIP to the correct Blackboard course dropbox.
- [ ] Send the instructor the repository link and any required presentation materials.

