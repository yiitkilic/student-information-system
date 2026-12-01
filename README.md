# Student Information System

An individual System Programming term project: a C++ command-line Student Information System backed by PostgreSQL and operated with Docker containers and Bash scripts.

## Project status

The initial project foundation is in place. The C++17 application includes CRUD operations through libpqxx, input validation, transaction usage, and timestamped logging. Unit tests cover input validation. PostgreSQL integration tests exercise insert, list, update, delete, duplicate-record handling, and explicit rollback against a disposable PostgreSQL test service in GitHub Actions. The local Docker network and volume lifecycle still require a live demonstration on the development machine.

## Planned capabilities

- Add, list, update, and delete student records.
- PostgreSQL access through libpqxx with transaction management.
- Input validation, error handling, and operation logging.
- Unit and PostgreSQL integration tests.
- Two Docker containers: the application and the official PostgreSQL image.
- Bash orchestration scripts; Docker Compose is not used.
- GitHub Actions build, test, and ShellCheck workflow.
- Public application image on Docker Hub.

## Repository layout

- include/: C++ public headers
- src/: C++ implementation
- tests/: unit and integration tests
- scripts/: Docker lifecycle and publishing scripts
- .github/workflows/: GitHub Actions
- CMakeLists.txt, Dockerfile, .env.example, README.md, INSTALL.md, MANUAL.md

## Quick start

1. Follow INSTALL.md.
2. Copy .env.example to .env and set a strong POSTGRES_PASSWORD.
3. Start the containers with ./scripts/start.sh.
4. Run ./sis --help to see the CLI usage.

See MANUAL.md for command examples and lifecycle operations.

## Build and test locally

Unit tests:

    cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug
    cmake --build build --parallel
    ctest --test-dir build --output-on-failure

PostgreSQL integration tests require a disposable database and TEST_DATABASE_URL:

    cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug -DSIS_ENABLE_INTEGRATION_TESTS=ON
    cmake --build build --parallel
    TEST_DATABASE_URL="host=127.0.0.1 port=5432 dbname=sis_test user=sis_test password=sis_test_password" ctest --test-dir build --output-on-failure

## Docker Hub

The final public application image URL will be added here after the Docker Hub repository is created and the final image is published. The configured name format is <dockerhub-username>/sis-project-app.

## Security

- Never commit .env, database passwords, access tokens, or other credentials.
- .env.example contains placeholders only.
- The database is connected to the application over a private user-defined Docker bridge network.
- scripts/stop.sh preserves the named database volume; scripts/reset.sh deletes it.

## Academic integrity

This is an individual course project. Keep commit messages meaningful, make changes through feature branches and pull requests, and cite external references used during development.
