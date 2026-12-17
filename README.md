# Student Information System

An individual System Programming term project: a C++ command-line Student Information System backed by PostgreSQL and operated with Docker containers and Bash scripts.

## Project status

The C++17 application includes PostgreSQL CRUD operations through libpqxx 7.10.7, a dedicated CLI argument parser, input validation, transaction usage, and timestamped logging. Automated tests include 12 input-validation checks, 15 CLI-parser checks, and 21 PostgreSQL integration checks across three CTest executables.

The Docker smoke test starts the two-container system twice, checks the CLI CRUD commands, verifies that the database volume persists after stop.sh, and confirms reset.sh removes the volume.

## Features

- Add, list, update, and delete student records.
- PostgreSQL access through libpqxx 7.10.7 with transaction management.
- Input validation, meaningful error handling, and timestamped operation logging.
- 48 unit/integration assertions across three CTest executables, plus Docker lifecycle smoke tests.
- Two Docker containers: the application and the official PostgreSQL image.
- Bash orchestration; Docker Compose is not used.
- GitHub Actions build, test, ShellCheck, and Docker lifecycle checks.

## Repository layout

- include/: C++ public headers
- src/: C++ implementation
- tests/: unit, integration, and Docker smoke tests
- scripts/: Docker lifecycle, libpqxx installation, and publishing scripts
- .github/workflows/: GitHub Actions CI and optional Docker Hub publishing
- CMakeLists.txt, Dockerfile, .env.example, README.md, INSTALL.md, MANUAL.md

## Quick start

1. Follow INSTALL.md.
2. Copy .env.example to .env and set a strong POSTGRES_PASSWORD.
3. Start the system with ./scripts/start.sh.
4. Use ./sis --help to display CLI usage.

See [MANUAL.md](MANUAL.md) for CRUD examples and container lifecycle operations. The timed [live demo script and Q&A](docs/DEMO_SCRIPT.md) and the [release/submission checklist](docs/RELEASE_CHECKLIST.md) are also available.

## Build and test locally

Install the pinned library first:

    ./scripts/install-libpqxx.sh
    pkg-config --modversion libpqxx

The installed version must be 7.10.7.

Unit tests:

    cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug
    cmake --build build --parallel
    ctest --test-dir build --output-on-failure

PostgreSQL integration tests require a disposable database and TEST_DATABASE_URL:

    cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug -DSIS_ENABLE_INTEGRATION_TESTS=ON
    cmake --build build --parallel
    TEST_DATABASE_URL="host=127.0.0.1 port=5432 dbname=sis_test user=sis_test password=sis_test_password" ctest --test-dir build --output-on-failure

Check all shell scripts:

    shellcheck scripts/*.sh tests/*.sh sis

Run the complete Docker lifecycle smoke test (Docker daemon must be running):

    bash tests/docker_smoke.sh

## Create the Blackboard submission ZIP

After committing all final changes, run:

    bash scripts/package-submission.sh

By default, the archive is named `230304029 - YIGIT - KILIC.zip` and is written to `dist/`. The script includes committed project files only, excludes Git metadata and local secrets, and verifies required deliverables. You can override the filename parts with `STUDENT_NUMBER`, `STUDENT_NAME`, and `STUDENT_SURNAME` environment variables. Place presentation files in a tracked `presentation/` directory if they should be included in a repository archive.

## Docker Hub

The public application image has been published successfully. GitHub Actions workflow run [#111 — Publish Docker Hub Image](https://github.com/yiitkilic/student-information-system/actions/runs/50176259219) built and pushed both `v1.0` and `latest` tags to the public `sis-project-app` repository using the namespace stored in the `DOCKERHUB_USERNAME` Actions secret.

Pull the image after replacing `<dockerhub-username>` with the namespace shown on the Docker Hub repository page:

```bash
docker pull <dockerhub-username>/sis-project-app:v1.0
docker pull <dockerhub-username>/sis-project-app:latest
```

The guarded [GitHub v1.0 Release workflow run #112](https://github.com/yiitkilic/student-information-system/actions/runs/50178515239) completed successfully. It verified that both public tags could be pulled without a Docker Hub login, then created the `v1.0` Git tag and [GitHub release](https://github.com/yiitkilic/student-information-system/releases/tag/v1.0). The Docker Hub namespace is intentionally not guessed here because GitHub masks the account secret in workflow logs; replace the placeholder above with the exact namespace from the account before treating this README link as final.

The alternative local publishing route is to configure `DOCKERHUB_IMAGE` in `.env`, run `docker login`, and execute `./scripts/push.sh`.

## Security

- Never commit .env, database passwords, access tokens, or other credentials.
- .env.example contains placeholders only.
- The application and PostgreSQL containers communicate over a private user-defined Docker bridge network.
- stop.sh preserves the named database volume; reset.sh deletes it.

## Academic integrity

This is an individual course project. Keep commit messages meaningful, make changes through feature branches and pull requests, and cite external references used during development.
