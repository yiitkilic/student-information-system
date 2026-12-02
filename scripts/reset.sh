#!/usr/bin/env bash
set -Eeuo pipefail

DB_CONTAINER="${DB_CONTAINER:-sis-db}"
APP_CONTAINER="${APP_CONTAINER:-sis-app}"
DOCKER_NETWORK="${DOCKER_NETWORK:-sis-network}"
DOCKER_VOLUME="${DOCKER_VOLUME:-sis-postgres-data}"

cleanup_on_error() {
    local exit_code=$?
    if (( exit_code != 0 )); then
        echo "Reset operation failed; retrying removal of all project resources." >&2
        docker rm -f "${APP_CONTAINER}" "${DB_CONTAINER}" >/dev/null 2>&1 || true
        docker network rm "${DOCKER_NETWORK}" >/dev/null 2>&1 || true
        docker volume rm "${DOCKER_VOLUME}" >/dev/null 2>&1 || true
    fi
}
trap cleanup_on_error EXIT

docker rm -f "${APP_CONTAINER}" "${DB_CONTAINER}" >/dev/null 2>&1 || true
docker network rm "${DOCKER_NETWORK}" >/dev/null 2>&1 || true
docker volume rm "${DOCKER_VOLUME}" >/dev/null 2>&1 || true

echo "Containers, network, and database volume removed. All persisted student records were deleted."
