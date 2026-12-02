# Release and Submission Checklist

This document records the remaining release actions. It deliberately distinguishes repository work that has been verified from actions that require the student's own accounts or computer.

## Verified in the repository

- [x] C++17 CLI with add, list, update, and delete operations.
- [x] PostgreSQL access through libpqxx 7.10.7.
- [x] Input validation, logging, exception handling, and transaction handling.
- [x] 12 input-validation checks.
- [x] 15 CLI parser checks.
- [x] 21 PostgreSQL integration checks.
- [x] Three CTest executables (48 assertions total).
- [x] Dockerfile with separate build/runtime stages.
- [x] PostgreSQL and application containers, private bridge network, named volume.
- [x] Bash scripts: start.sh, stop.sh, reset.sh, status.sh, push.sh.
- [x] No Docker Compose file.
- [x] README.md, INSTALL.md, MANUAL.md, LICENSE, .gitignore, .env.example.
- [x] GitHub Actions workflow succeeds on develop, including build, all tests, ShellCheck, Docker lifecycle smoke tests, and Blackboard ZIP artifact upload.
- [x] Optional Docker Hub publishing workflow is ready and requires account-owned Actions secrets.
- [x] Main/develop/feature branch structure and PR-based development are in place.

## Required before calling the release complete

- [ ] Confirm the student's Docker Hub username belongs to the account registered with the official school email.
- [ ] Create the public Docker Hub repository named `sis-project-app`.
- [ ] Add repository Actions secrets `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` (access token with write permission).
- [ ] Run the `Publish Docker Hub Image` workflow manually with image tag `v1.0`, or push a `v1.0` tag.
- [ ] Alternatively, set `DOCKERHUB_IMAGE=<dockerhub-username>/sis-project-app` in the local, ignored `.env` file.
- [ ] Authenticate locally with `docker login` (never commit a token or password).
- [ ] Run `./scripts/push.sh` to publish `v1.0` and `latest`.
- [ ] Open the public Docker Hub page in a private browser window and verify that an unauthenticated user can access the image.
- [ ] Replace the Docker Hub placeholder in README.md with the real public link.
- [ ] Run the full installation and Docker demo on the student's own WSL/Docker Desktop setup.
- [ ] Add the required weekly notes to the repository Wiki.
- [ ] Make and record the required updates in GitHub Projects.
- [ ] Confirm all required GitHub activity counts against the instructor's rubric.
- [ ] After the image is public and local WSL verification is complete, run Actions → Create GitHub v1.0 Release from the `main` branch; it checks the public `v1.0` and `latest` tags, requires local-test confirmation, and creates the Git tag/release.
- [ ] Prepare the Blackboard ZIP using the exact filename format required by the instructor and upload it to the correct course dropbox.

## Commands for the student's local final verification

```bash
cp .env.example .env
# Edit .env and set a strong POSTGRES_PASSWORD and the real DOCKERHUB_IMAGE.
./scripts/start.sh
./scripts/start.sh
./scripts/status.sh
./sis --help
shellcheck scripts/*.sh tests/*.sh sis
bash tests/docker_smoke.sh
```

For integration tests on a local disposable PostgreSQL database, follow the exact setup in INSTALL.md. Do not point the integration test at a database containing important data.

## Docker Hub publishing

### GitHub Actions route

1. Create the public `sis-project-app` repository in Docker Hub.
2. In GitHub, open Settings → Secrets and variables → Actions.
3. Add `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` (Docker Hub access token with write permission).
4. Run Actions → Publish Docker Hub Image → Run workflow, set image tag to `v1.0`, and start the workflow.
5. Verify the public `v1.0` and `latest` tags from a signed-out browser/session.
6. Run Actions → Create GitHub v1.0 Release from the `main` branch. Confirm the local WSL/Docker smoke test has been performed when prompted.

### Local route

```bash
# After configuring DOCKERHUB_IMAGE in .env:
docker login
./scripts/push.sh
```

The publishing command or workflow must use the account owner's credentials. Do not store account credentials in repository files, shell history, or screenshots.

## Important date note

The supplied project guideline lists 18 December 2025 as the Blackboard deadline and 22–29 December 2025 as the presentation window. Those dates are in the past as of 2 December 2026. The student must ask the instructor whether a late submission or a new submission window is accepted; repository work cannot change the course's late-submission cap or attendance rule.
