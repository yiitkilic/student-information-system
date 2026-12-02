# Live Demo Script and Q&A

This script is designed for a 6–8 minute demonstration of the Student Information System. It assumes Ubuntu/WSL, Docker Desktop with WSL integration, and the project dependencies are installed as described in [INSTALL.md](../INSTALL.md).

## Before the presentation

1. Open a terminal in the project root.
2. Confirm Docker Desktop is running and WSL integration is enabled.
3. Confirm `.env` exists and contains a strong local database password. Do not show the password on screen.
4. Check that the Docker Hub username and public image are configured only if image publishing is part of the demonstration.
5. Keep the terminal font large enough for the audience.

## Demonstration sequence

### 1. Explain the architecture (about 45 seconds)

- The application is a C++17 command-line program.
- It accesses PostgreSQL through libpqxx.
- PostgreSQL and the application run in separate containers.
- A private user-defined bridge network connects the containers.
- A named Docker volume stores database files.
- Bash scripts manage the lifecycle; Docker Compose is not used.

### 2. Start the containers twice (about 45 seconds)

Run:

```bash
./scripts/start.sh
./scripts/start.sh
./scripts/status.sh
```

Explain that the startup script creates missing resources, waits for PostgreSQL with `pg_isready`, builds the application image, and can be run again without creating duplicate containers, networks, or volumes.

### 3. Show the CLI help (about 20 seconds)

```bash
./sis --help
```

Point out the four CRUD commands: `add`, `list`, `update`, and `delete`.

### 4. Perform a complete CRUD cycle (about 2 minutes)

Use a fresh ID that is not already in your local database. The examples use ID `9001`.

```bash
./sis add --id 9001 --name Ada --surname Lovelace --dept CSE --email ada.lovelace@example.edu
./sis list
./sis update --id 9001 --name Augusta --email ada.updated@example.edu
./sis list
./sis delete --id 9001
./sis list
```

Explain that write operations use database transactions and parameterized SQL. The final list should no longer contain student 9001.

### 5. Show validation and duplicate handling (about 45 seconds)

Use a new test ID and an invalid email:

```bash
./sis add --id 9002 --name Test --surname User --dept CSE --email not-an-email
```

The application should reject the invalid email before inserting a row. To show duplicate handling, first add a student with a chosen email, then try a different ID with that same email. The second insert should be rejected and the original record should remain unchanged.

### 6. Demonstrate persistence across stop/start (about 1 minute)

Insert a temporary record (for example, ID `9010`), then run:

```bash
./scripts/stop.sh
./scripts/start.sh
./sis list
```

Show that record 9010 still exists. Explain that `stop.sh` removes the containers and private network but preserves the named database volume.

Remove the temporary record after the demonstration:

```bash
./sis delete --id 9010
```

### 7. Explain tests and CI (about 1 minute)

Show the GitHub Actions workflow and explain that it:

- installs the pinned libpqxx 7.10.7 dependency;
- configures and builds the C++17 project;
- runs 12 input-validation checks, 15 CLI-parser checks, and 21 PostgreSQL integration checks across three CTest executables;
- runs ShellCheck on the Bash scripts;
- runs a Docker lifecycle smoke test covering startup, CRUD, duplicate handling, volume persistence, stop, and reset.

The latest workflow evidence is available on the [GitHub Actions page](https://github.com/yiitkilic/student-information-system/actions). Open the newest successful `develop` run before the presentation.

## Safety notes

- Do not display the contents of `.env` or any credential.
- Do not run `./scripts/reset.sh` against a database containing data you need. It deletes the named volume and all records in it.
- Use disposable IDs and remove demo records when finished.
- If Docker is unavailable on the presentation computer, explain the container topology and use the already-green CI run as supporting evidence; do not claim a live Docker run succeeded on that computer.

## Expected questions and suggested answers

**Why use PostgreSQL instead of storing records in a file?**  
PostgreSQL provides a relational database, constraints, durable storage, and transaction support that fit structured student records.

**What does libpqxx do?**  
It is the C++ client library used by the application to connect to PostgreSQL and execute database operations.

**Why are transactions important?**  
They group related database work so a successful operation can commit, while a failed operation can roll back instead of leaving a partial update.

**How do the two containers communicate?**  
They share a private user-defined Docker bridge network. The application uses the database container name as its host.

**What is the purpose of the named volume?**  
It stores PostgreSQL data independently from the database container, so removing/recreating the container does not remove the data.

**Why is Docker Compose not used?**  
The assignment explicitly prohibits it. The five Bash scripts create and manage the network, volume, database, and application containers directly.

**What is the difference between unit and integration tests?**  
The 12 validator checks and 15 CLI parser checks run independently of PostgreSQL. The 21 integration checks connect to a disposable PostgreSQL instance and verify CRUD, duplicate handling, CHECK constraints, and rollback behavior.

**What is the role of GitHub Actions?**  
It automatically builds the project, runs all three CTest executables and ShellCheck, executes the Docker lifecycle smoke test, and creates/uploads the Blackboard submission ZIP artifact. Docker Hub publishing is a separate workflow and requires the account owner's repository secrets.

**Why is libpqxx pinned to version 7.10.7?**  
Pinning the dependency keeps local and CI builds reproducible and avoids silently changing behavior when the system package version changes.

**What does reset.sh do?**  
It removes the app/database containers, private network, and named database volume. It is intentionally destructive and should only be used when the stored records can be discarded.
