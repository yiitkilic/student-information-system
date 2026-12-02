# Installation

These instructions target Ubuntu 22.04 or newer. Docker Desktop with WSL 2 integration is suitable on Windows.

## 1. Install base development dependencies

    sudo apt update
    sudo apt install -y build-essential ca-certificates cmake git libpq-dev pkg-config postgresql-client shellcheck

Verify the tools:

    g++ --version
    cmake --version
    git --version
    pkg-config --version
    shellcheck --version

## 2. Get the project

    git clone https://github.com/yiitkilic/student-information-system.git
    cd student-information-system

Use a feature branch for development, not direct commits to main or develop.

## 3. Install the pinned PostgreSQL C++ client library

The project uses libpqxx 7.10.7. The helper builds this exact upstream release into /usr/local so Ubuntu package updates do not silently change the C++ client version.

    ./scripts/install-libpqxx.sh
    pkg-config --modversion libpqxx

The version command must print:

    7.10.7

Do not substitute the Ubuntu libpqxx-dev package for this project build.

## 4. Install Docker

On Windows, install Docker Desktop and enable Settings → Resources → WSL Integration for the Ubuntu distribution.

Verify that the Docker daemon is running:

    docker --version
    docker run --rm hello-world

## 5. Configure environment variables

    cp .env.example .env

Edit .env and replace POSTGRES_PASSWORD with a strong password. The .env file is ignored by Git. Set DOCKERHUB_IMAGE to the actual public Docker Hub repository before publishing.

## 6. Build and run

    ./scripts/start.sh
    ./sis --help

The start script creates the private Docker network and named volume if missing, starts PostgreSQL, waits for readiness with pg_isready, builds the application image, and starts the application container. Running start.sh again is intended to be safe.

The Dockerfile builds and uses the same pinned libpqxx 7.10.7 release.

## 7. Run tests and static checks

Unit tests:

    cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug
    cmake --build build --parallel
    ctest --test-dir build --output-on-failure

PostgreSQL integration tests require a disposable database and TEST_DATABASE_URL:

    cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug -DSIS_ENABLE_INTEGRATION_TESTS=ON
    cmake --build build --parallel
    TEST_DATABASE_URL="host=127.0.0.1 port=5432 dbname=sis_test user=sis_test password=sis_test_password" ctest --test-dir build --output-on-failure

Run ShellCheck:

    shellcheck scripts/*.sh tests/*.sh sis

Run the complete Docker lifecycle and CLI smoke test (Docker daemon must be running):

    bash tests/docker_smoke.sh

The smoke test creates temporary containers, a private network, and a named volume. It runs start.sh twice, exercises CLI CRUD commands, checks data persistence after stop.sh, and finally removes its temporary resources with reset.sh.

## Troubleshooting

- Docker permission denied: confirm Docker Desktop is running and Ubuntu WSL integration is enabled. Run wsl --shutdown from PowerShell, then reopen Ubuntu.
- Database not ready: inspect ./scripts/status.sh and docker logs sis-db.
- Missing libpqxx: rerun ./scripts/install-libpqxx.sh after checking that base development dependencies are installed.
- Reset required: ./scripts/reset.sh deletes the database volume and all persisted student records.
