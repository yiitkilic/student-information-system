#!/usr/bin/env bash
set -euo pipefail
DB_CONTAINER="${DB_CONTAINER:-sis-db}"
APP_CONTAINER="${APP_CONTAINER:-sis-app}"
DOCKER_NETWORK="${DOCKER_NETWORK:-sis-network}"
docker rm -f "${APP_CONTAINER}" "${DB_CONTAINER}" >/dev/null 2>&1 || true
docker network rm "${DOCKER_NETWORK}" >/dev/null 2>&1 || true
echo "Containers and private network removed. Named database volume preserved."
