#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
STUDENT_NUMBER="${STUDENT_NUMBER:-230304029}"
STUDENT_NAME="${STUDENT_NAME:-YIGIT}"
STUDENT_SURNAME="${STUDENT_SURNAME:-KILIC}"
OUTPUT_DIR="${OUTPUT_DIR:-${ROOT_DIR}/dist}"
REPO_NAME="$(basename -- "${ROOT_DIR}")"

if [[ ! "${STUDENT_NUMBER}" =~ ^[0-9]+$ ]]; then
    echo "STUDENT_NUMBER must contain digits only." >&2
    exit 1
fi
if [[ ! "${STUDENT_NAME}" =~ ^[A-Za-z]+$ || ! "${STUDENT_SURNAME}" =~ ^[A-Za-z]+$ ]]; then
    echo "STUDENT_NAME and STUDENT_SURNAME must contain ASCII letters only." >&2
    exit 1
fi
if ! git -C "${ROOT_DIR}" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "This script must run inside the Git project repository." >&2
    exit 1
fi

for required_file in README.md INSTALL.md MANUAL.md Dockerfile CMakeLists.txt LICENSE .gitignore .env.example \
    scripts/start.sh scripts/stop.sh scripts/reset.sh scripts/status.sh scripts/push.sh \
    .github/workflows/ci.yml; do
    if [[ ! -f "${ROOT_DIR}/${required_file}" ]]; then
        echo "Required submission file is missing: ${required_file}" >&2
        exit 1
    fi
done

if git -C "${ROOT_DIR}" ls-files --error-unmatch .env >/dev/null 2>&1; then
    echo "Refusing to package: .env is tracked by Git. Remove it from the repository first." >&2
    exit 1
fi

mkdir -p "${OUTPUT_DIR}"
OUTPUT_FILE="${OUTPUT_DIR}/${STUDENT_NUMBER} - ${STUDENT_NAME} - ${STUDENT_SURNAME}.zip"
TEMP_FILE="${OUTPUT_FILE}.tmp"

cleanup() {
    rm -f "${TEMP_FILE}"
}
trap cleanup EXIT

# git archive includes committed files only and excludes .git, ignored build output,
# local virtual environments, and untracked secrets.
git -C "${ROOT_DIR}" archive --format=zip --prefix="${REPO_NAME}/" --output="${TEMP_FILE}" HEAD

python3 - "${TEMP_FILE}" "${REPO_NAME}" <<'PY'
import sys
import zipfile

archive_path, prefix = sys.argv[1], sys.argv[2] + "/"
required = [
    "README.md", "INSTALL.md", "MANUAL.md", "Dockerfile", "CMakeLists.txt",
    "LICENSE", ".gitignore", ".env.example",
    "scripts/start.sh", "scripts/stop.sh", "scripts/reset.sh",
    "scripts/status.sh", "scripts/push.sh", ".github/workflows/ci.yml",
]
with zipfile.ZipFile(archive_path, "r") as archive:
    names = set(archive.namelist())
    missing = [prefix + path for path in required if prefix + path not in names]
    if missing:
        raise SystemExit("Archive is missing required files: " + ", ".join(missing))
    if prefix + ".env" in names or any(name.startswith(prefix + ".git/") for name in names):
        raise SystemExit("Archive contains a local secret file or Git metadata.")
    if any(name.endswith("/docker-compose.yml") for name in names):
        raise SystemExit("Unexpected docker-compose.yml found in the submission.")
PY

mv -- "${TEMP_FILE}" "${OUTPUT_FILE}"
trap - EXIT
echo "Submission archive created: ${OUTPUT_FILE}"
echo "Only committed Git files were included. Commit the final changes before packaging."
