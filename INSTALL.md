# Installation

These instructions target Ubuntu 22.04 or newer. Docker Desktop with WSL 2 integration is suitable on Windows.

## 1. Install development dependencies

```bash
sudo apt update
sudo apt install -y build-essential cmake git pkg-config libpqxx-dev libpq-dev postgresql-client shellcheck
```

Verify the tools:

```bash
g++ --version
cmake --version
pkg-config --modversion libpqxx
shellcheck --version
```

## 2. Install Docker

On Windows, install Docker Desktop and enable **Settings → Resources → WSL Integration** for the Ubuntu distribution. Then verify from Ubuntu:

```bash
docker --version
docker run --rm hello-world
```

## 3. Get the project

```bash
git clone https://github.com/yiitkilic/student-information-system.git
cd student-information-system
```

Use a feature branch for development, not direct commits to `main` or `develop`.

## 4. Configure environment variables

```bash
cp .env.example .env
```

Edit `.env` and replace `POSTGRES_PASSWORD` with a strong password. The `.env` file is ignored by Git. Set `DOCKERHUB_IMAGE` to the actual public Docker Hub repository before publishing.

## 5. Build and run

```bash
./scripts/start.sh
./sis --help
```

The start script creates a private Docker network and named volume when missing, starts PostgreSQL, waits for readiness with `pg_isready`, builds the application image, and starts the application container.

## 6. Run tests and static checks

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug
cmake --build build --parallel
ctest --test-dir build --output-on-failure
shellcheck scripts/*.sh sis
```

## Troubleshooting

- **Docker permission denied:** confirm Docker Desktop is running and Ubuntu WSL integration is enabled. Run `wsl --shutdown` from PowerShell, then reopen Ubuntu.
- **Database not ready:** inspect `./scripts/status.sh` and `docker logs sis-db`.
- **Missing libpqxx:** install `libpqxx-dev` and `libpq-dev`, then rerun CMake configuration.
- **Reset required:** `./scripts/reset.sh` deletes the database volume and all persisted student records.
