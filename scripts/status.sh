#!/usr/bin/env bash
set -euo pipefail
DB_CONTAINER="${DB_CONTAINER:-sis-db}"
APP_CONTAINER="${APP_CONTAINER:-sis-app}"
DOCKER_NETWORK="${DOCKER_NETWORK:-sis-network}"
DOCKER_VOLUME="${DOCKER_VOLUME:-sis-postgres-data}"
echo "== Containers =="
docker ps -a --filter "name=^${DB_CONTAINER}$" --filter "name=^${APP_CONTAINER}$" --format 'table {{.Names}}\t{{.Status}}\t{{.Image}}'
echo
echo "== Network =="
if docker network inspect "${DOCKER_NETWORK}" >/dev/null 2>&1; then
    docker network inspect "${DOCKER_NETWORK}" --format 'Name: {{.Name}} | Driver: {{.Driver}}'
else
    echo "${DOCKER_NETWORK}: not found"
fi
echo
echo "== Volume =="
if docker volume inspect "${DOCKER_VOLUME}" >/dev/null 2>&1; then
    docker volume inspect "${DOCKER_VOLUME}" --format 'Name: {{.Name}}'
else
    echo "${DOCKER_VOLUME}: not found"
fi
