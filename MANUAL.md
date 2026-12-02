# User Manual

## Start the system

Create `.env` from `.env.example`, choose a strong database password, and run:

```bash
./scripts/start.sh
```

The script reuses the named Docker network, volume, and database container when they already exist. It waits for PostgreSQL readiness before starting the application container. Running the script a second time is supported.

## Command-line interface

The project wrapper `./sis` runs the CLI inside the application container.

### Add a student

```bash
./sis add --id 1001 --name Ali --surname Yilmaz --dept CSE --email ali@example.edu
```

### List students

```bash
./sis list
```

### Update a student

At least one optional field must be supplied:

```bash
./sis update --id 1001 --email ali.yilmaz@example.edu
./sis update --id 1001 --name Alihan --surname Yilmaz --dept ComputerEngineering
```

### Delete a student

```bash
./sis delete --id 1001
```

Use `./sis --help` to display the supported commands. IDs must be positive integers. Name, surname, and department values cannot be empty. Email addresses are validated. Duplicate IDs and email addresses are rejected by the database layer. Invalid options, missing values, and duplicate command-line options produce error messages.

## Container lifecycle

```bash
./scripts/status.sh
./scripts/stop.sh
./scripts/start.sh
```

- `status.sh` reports container and Docker resource status.
- `stop.sh` removes the application and database containers and private network. The named database volume is preserved.
- `reset.sh` removes the containers, network, and database volume. **This permanently deletes stored student records.**

## Run tests

See [INSTALL.md](INSTALL.md) for build, unit test, integration test, ShellCheck, and Docker smoke-test commands.

## Publish the image

After creating a public Docker Hub repository and setting `DOCKERHUB_IMAGE` in `.env`, authenticate with `docker login` and run:

```bash
./scripts/push.sh
```

Do not store Docker Hub credentials in the repository.
