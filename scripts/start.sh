#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-${ROOT_DIR}/.env}"

if [[ ! -f "${ENV_FILE}" ]]; then
    cp "${ROOT_DIR}/.env.example" "${ENV_FILE}"
    echo "Created .env from .env.example. Set POSTGRES_PASSWORD, then run this script again."
    exit 1
fi

set -a
# shellcheck disable=SC1090
source "${ENV_FILE}"
set +a

: "${POSTGRES_DB:?POSTGRES_DB must be set in .env}"
: "${POSTGRES_USER:?POSTGRES_USER must be set in .env}"
: "${POSTGRES_PASSWORD:?POSTGRES_PASSWORD must be set in .env}"

DB_CONTAINER="${DB_CONTAINER:-sis-db}"
APP_CONTAINER="${APP_CONTAINER:-sis-app}"
DOCKER_NETWORK="${DOCKER_NETWORK:-sis-network}"
DOCKER_VOLUME="${DOCKER_VOLUME:-sis-postgres-data}"
APP_IMAGE="${APP_IMAGE:-sis-project-app:local}"

cleanup() {
    local exit_code=$?
    unset POSTGRES_PASSWORD || true
    if (( exit_code != 0 )); then
        echo "Startup failed (exit code ${exit_code}); removing the incomplete application container." >&2
        docker rm -f "${APP_CONTAINER}" >/dev/null 2>&1 || true
        echo "The PostgreSQL container and named volume were preserved." >&2
    fi
}
trap cleanup EXIT

ensure_network_membership() {
    local container_name="$1"
    local attached_networks
    attached_networks="$(docker inspect --format '{{range $name, $_ := .NetworkSettings.Networks}}{{println $name}}{{end}}' "${container_name}")"
    if ! grep -Fxq "${DOCKER_NETWORK}" <<< "${attached_networks}"; then
        docker network connect "${DOCKER_NETWORK}" "${container_name}"
    fi
}

docker network inspect "${DOCKER_NETWORK}" >/dev/null 2>&1 || docker network create "${DOCKER_NETWORK}" >/dev/null
docker volume inspect "${DOCKER_VOLUME}" >/dev/null 2>&1 || docker volume create "${DOCKER_VOLUME}" >/dev/null

if docker container inspect "${DB_CONTAINER}" >/dev/null 2>&1; then
    ensure_network_membership "${DB_CONTAINER}"
    if [[ "$(docker inspect --format '{{.State.Running}}' "${DB_CONTAINER}")" != true ]]; then
        docker start "${DB_CONTAINER}" >/dev/null
    fi
else
    docker run -d \
        --name "${DB_CONTAINER}" \
        --restart unless-stopped \
        --network "${DOCKER_NETWORK}" \
        --volume "${DOCKER_VOLUME}:/var/lib/postgresql" \
        --env POSTGRES_DB="${POSTGRES_DB}" \
        --env POSTGRES_USER="${POSTGRES_USER}" \
        --env POSTGRES_PASSWORD="${POSTGRES_PASSWORD}" \
        postgres:latest >/dev/null
fi

echo "Waiting for PostgreSQL readiness..."
ready=false
for attempt in {1..30}; do
    echo "Waiting for PostgreSQL (${attempt}/30)..."
    if docker exec "${DB_CONTAINER}" pg_isready -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" >/dev/null 2>&1; then
        ready=true
        break
    fi
    sleep 2
done

if [[ "${ready}" != true ]]; then
    echo "PostgreSQL did not become ready within 60 seconds." >&2
    exit 1
fi

docker build --tag "${APP_IMAGE}" "${ROOT_DIR}"
docker rm -f "${APP_CONTAINER}" >/dev/null 2>&1 || true
docker run -d \
    --name "${APP_CONTAINER}" \
    --restart unless-stopped \
    --network "${DOCKER_NETWORK}" \
    --env DB_HOST="${DB_CONTAINER}" \
    --env DB_PORT=5432 \
    --env DB_NAME="${POSTGRES_DB}" \
    --env DB_USER="${POSTGRES_USER}" \
    --env DB_PASSWORD="${POSTGRES_PASSWORD}" \
    --entrypoint /bin/sh \
    "${APP_IMAGE}" -c 'while :; do sleep 3600; done' >/dev/null

echo "Student Information System is ready. Run ./sis --help."
