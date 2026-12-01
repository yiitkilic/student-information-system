#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-${ROOT_DIR}/.env}"
TAGGED_IMAGES=()

cleanup_on_error() {
    local exit_code=$?
    if (( exit_code != 0 )); then
        echo "Image publishing failed; removing temporary tags created by this script." >&2
        for image in "${TAGGED_IMAGES[@]}"; do
            docker image rm "${image}" >/dev/null 2>&1 || true
        done
    fi
}
trap cleanup_on_error EXIT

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
TAGGED_IMAGES=("${DOCKERHUB_IMAGE}:${DOCKERHUB_TAG}" "${DOCKERHUB_IMAGE}:latest")
docker tag "${APP_IMAGE}" "${TAGGED_IMAGES[0]}"
docker tag "${APP_IMAGE}" "${TAGGED_IMAGES[1]}"
docker push "${TAGGED_IMAGES[0]}"
docker push "${TAGGED_IMAGES[1]}"

echo "Published ${TAGGED_IMAGES[0]} and ${TAGGED_IMAGES[1]}."
