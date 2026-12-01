# User Manual

## Start the system

Create `.env` from `.env.example`, choose a strong database password, and run:

```bash
./scripts/start.sh
```

The script reuses the named Docker network, volume, and database container when they already exist.

## Command-line interface

The project wrapper `./sis` runs the CLI inside the application container.

```bash
./sis add --id 1001 --name Ali --surname Yilmaz --dept CSE --email ali@example.edu
./sis list
./sis update --id 1001 --email ali.yilmaz@example.edu
./sis delete --id 1001
```

Use `./sis --help` to display the commands supported by the current build. Command behavior and examples will be updated as each feature is implemented and verified.

## Container lifecycle

```bash
./scripts/status.sh
./scripts/stop.sh
./scripts/start.sh
```

- `status.sh` reports container and Docker resource status.
- `stop.sh` removes the application and database containers and private network. The named database volume is preserved.
- `reset.sh` removes the containers, network, and database volume. **This permanently deletes stored student records.**

## Publish the image

After creating a public Docker Hub repository and setting `DOCKERHUB_IMAGE` in `.env`, authenticate with `docker login` and run:

```bash
./scripts/push.sh
```

Do not store Docker Hub credentials in the repository.
