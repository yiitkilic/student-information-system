#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/.env"
if [[ ! -f "${ENV_FILE}" ]]; then
    echo "Missing .env. Copy .env.example and configure Docker Hub settings." >&2
    exit 1
fi
set -a
# shellcheck disable=SC1090
source "${ENV_FILE}"
set +a
: "${DOCKERHUB_IMAGE:?Set DOCKERHUB_IMAGE in .env}"
APP_IMAGE="${APP_IMAGE:-sis-project-app:local}"
DOCKERHUB_TAG="${DOCKERHUB_TAG:-v1.0}"
if [[ "${DOCKERHUB_IMAGE}" == your-dockerhub-username/* ]]; then
    echo "Replace the example Docker Hub username in .env before publishing." >&2
    exit 1
fi
docker image inspect "${APP_IMAGE}" >/dev/null
docker tag "${APP_IMAGE}" "${DOCKERHUB_IMAGE}:${DOCKERHUB_TAG}"
docker tag "${APP_IMAGE}" "${DOCKERHUB_IMAGE}:latest"
docker push "${DOCKERHUB_IMAGE}:${DOCKERHUB_TAG}"
docker push "${DOCKERHUB_IMAGE}:latest"
echo "Published ${DOCKERHUB_IMAGE}:${DOCKERHUB_TAG} and :latest."
