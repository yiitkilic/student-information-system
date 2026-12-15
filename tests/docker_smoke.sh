#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP_ENV="$(mktemp "${TMPDIR:-/tmp}/sis-ci-env.XXXXXX")"

export DB_CONTAINER="sis-ci-db"
export APP_CONTAINER="sis-ci-app"
export DOCKER_NETWORK="sis-ci-network"
export DOCKER_VOLUME="sis-ci-volume"
export APP_IMAGE="sis-project-app:ci-smoke"
export ENV_FILE="${TEMP_ENV}"

cleanup() {
    local exit_code=$?
    "${ROOT_DIR}/scripts/reset.sh" >/dev/null 2>&1 || true
    rm -f "${TEMP_ENV}"
    if (( exit_code != 0 )); then
        echo "Docker smoke test failed; temporary resources were cleaned up." >&2
    fi
}
trap cleanup EXIT

cat > "${TEMP_ENV}" <<EOF
POSTGRES_DB=sis_ci_db
POSTGRES_USER=sis_ci_user
POSTGRES_PASSWORD=Sis-CI-Temp-Password-2026
APP_IMAGE=${APP_IMAGE}
DOCKERHUB_IMAGE=your-dockerhub-username/sis-project-app
DOCKERHUB_TAG=v1.0
DB_CONTAINER=${DB_CONTAINER}
APP_CONTAINER=${APP_CONTAINER}
DOCKER_NETWORK=${DOCKER_NETWORK}
DOCKER_VOLUME=${DOCKER_VOLUME}
EOF

assert_contains() {
    local output="$1"
    local expected="$2"
    local description="$3"
    if ! grep -Fq -- "${expected}" <<< "${output}"; then
        echo "FAILED: ${description}" >&2
        echo "Expected to find: ${expected}" >&2
        echo "${output}" >&2
        return 1
    fi
    echo "PASS: ${description}"
}

run_cli() {
    docker exec "${APP_CONTAINER}" /usr/local/bin/sis "$@"
}

echo "== First startup =="
"${ROOT_DIR}/scripts/start.sh"
echo "== Second startup (idempotency check) =="
"${ROOT_DIR}/scripts/start.sh"

docker inspect "${DB_CONTAINER}" >/dev/null
docker inspect "${APP_CONTAINER}" >/dev/null
docker network inspect "${DOCKER_NETWORK}" >/dev/null
docker volume inspect "${DOCKER_VOLUME}" >/dev/null

db_networks="$(docker inspect --format '{{range $name, $_ := .NetworkSettings.Networks}}{{println $name}}{{end}}' "${DB_CONTAINER}")"
app_networks="$(docker inspect --format '{{range $name, $_ := .NetworkSettings.Networks}}{{println $name}}{{end}}' "${APP_CONTAINER}")"
assert_contains "${db_networks}" "${DOCKER_NETWORK}" "PostgreSQL container is attached to the project network"
assert_contains "${app_networks}" "${DOCKER_NETWORK}" "Application container is attached to the project network"

db_mounts="$(docker inspect --format '{{range .Mounts}}{{println .Name .Destination}}{{end}}' "${DB_CONTAINER}")"
assert_contains "${db_mounts}" "${DOCKER_VOLUME} /var/lib/postgresql" "PostgreSQL uses the named data volume"

help_output="$(run_cli --help)"
assert_contains "${help_output}" "Student Information System" "CLI help works in the app container"

if invalid_id_output="$(run_cli add --id 0 --name Invalid --surname ID --dept CSE --email invalid.id@example.edu 2>&1)"; then
    echo "FAILED: zero student ID was accepted" >&2
    exit 1
fi
assert_contains "${invalid_id_output}" "positive integer" "CLI rejects a non-positive student ID"

if invalid_email_output="$(run_cli add --id 290003 --name Invalid --surname Email --dept CSE --email not-an-email 2>&1)"; then
    echo "FAILED: malformed email was accepted" >&2
    exit 1
fi
assert_contains "${invalid_email_output}" "valid email" "CLI rejects a malformed email address"

if missing_field_output="$(run_cli add --id 290004 --name Missing --dept CSE --email missing.surname@example.edu 2>&1)"; then
    echo "FAILED: missing required surname was accepted" >&2
    exit 1
fi
assert_contains "${missing_field_output}" "Missing or empty required option: --surname" "CLI rejects a missing required field"

if duplicate_option_output="$(run_cli add --id 290005 --id 290006 --name Duplicate --surname Option --dept CSE --email duplicate.option@example.edu 2>&1)"; then
    echo "FAILED: duplicated command-line option was accepted" >&2
    exit 1
fi
assert_contains "${duplicate_option_output}" "duplicate option" "CLI rejects a duplicated command-line option"

add_output="$(run_cli add --id 290001 --name Ada --surname Lovelace --dept CSE --email ada.ci@example.edu)"
assert_contains "${add_output}" "Student added successfully" "CLI add works"

list_output="$(run_cli list)"
assert_contains "${list_output}" "ada.ci@example.edu" "CLI list returns the student"

update_output="$(run_cli update --id 290001 --name Augusta --email ada.updated@example.edu)"
assert_contains "${update_output}" "Student updated successfully" "CLI update works"

list_output="$(run_cli list)"
assert_contains "${list_output}" "ada.updated@example.edu" "CLI list returns updated email"
assert_contains "${list_output}" "Augusta" "CLI list returns updated name"

duplicate_output="$(run_cli add --id 290001 --name Duplicate --surname Student --dept CSE --email duplicate.ci@example.edu)"
assert_contains "${duplicate_output}" "already exists" "duplicate ID is handled safely"

second_output="$(run_cli add --id 290002 --name Grace --surname Hopper --dept CSE --email grace.ci@example.edu)"
assert_contains "${second_output}" "Student added successfully" "second student can be inserted"

duplicate_email_output="$(run_cli add --id 290003 --name Duplicate --surname Email --dept CSE --email grace.ci@example.edu)"
assert_contains "${duplicate_email_output}" "already exists" "duplicate email on insert is handled safely"

conflict_output="$(run_cli update --id 290001 --email grace.ci@example.edu)"
assert_contains "${conflict_output}" "email is already in use" "duplicate email update is rejected"

delete_output="$(run_cli delete --id 290001)"
assert_contains "${delete_output}" "Student deleted successfully" "CLI delete works"

list_output="$(run_cli list)"
if grep -Fq "ada.updated@example.edu" <<< "${list_output}"; then
    echo "FAILED: deleted student is still listed" >&2
    exit 1
fi
assert_contains "${list_output}" "grace.ci@example.edu" "other students remain after delete"

status_output="$("${ROOT_DIR}/scripts/status.sh")"
assert_contains "${status_output}" "${DB_CONTAINER}" "status script shows the database container"
assert_contains "${status_output}" "${DOCKER_VOLUME}" "status script shows the volume"

"${ROOT_DIR}/scripts/stop.sh"
if docker container inspect "${DB_CONTAINER}" >/dev/null 2>&1; then
    echo "FAILED: stop.sh did not remove the database container" >&2
    exit 1
fi
if docker container inspect "${APP_CONTAINER}" >/dev/null 2>&1; then
    echo "FAILED: stop.sh did not remove the application container" >&2
    exit 1
fi
if docker network inspect "${DOCKER_NETWORK}" >/dev/null 2>&1; then
    echo "FAILED: stop.sh did not remove the project network" >&2
    exit 1
fi
docker volume inspect "${DOCKER_VOLUME}" >/dev/null
echo "PASS: stop.sh preserves the database volume"

"${ROOT_DIR}/scripts/start.sh"
list_output="$(run_cli list)"
assert_contains "${list_output}" "grace.ci@example.edu" "student data persists after stop/start"

"${ROOT_DIR}/scripts/reset.sh"
if docker volume inspect "${DOCKER_VOLUME}" >/dev/null 2>&1; then
    echo "FAILED: reset.sh did not remove the named volume" >&2
    exit 1
fi
echo "PASS: reset.sh removes the named volume"
echo "All Docker lifecycle and CLI smoke checks passed."
