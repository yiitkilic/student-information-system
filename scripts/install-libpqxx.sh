#!/usr/bin/env bash
set -Eeuo pipefail

readonly LIBPQXX_VERSION="7.10.7"
readonly LIBPQXX_REPOSITORY="https://github.com/jtv/libpqxx.git"
readonly WORK_DIR="$(mktemp -d "\${TMPDIR:-/tmp}/libpqxx-\${LIBPQXX_VERSION}.XXXXXX")"
readonly SOURCE_DIR="\${WORK_DIR}/source"
readonly BUILD_DIR="\${WORK_DIR}/build"

cleanup() {
    rm -rf "\${WORK_DIR}"
}
trap cleanup EXIT

for tool in git cmake pkg-config; do
    if ! command -v "\${tool}" >/dev/null 2>&1; then
        echo "Missing required tool: \${tool}" >&2
        exit 1
    fi
done

if ! command -v c++ >/dev/null 2>&1; then
    echo "A C++ compiler is required. Install build-essential first." >&2
    exit 1
fi

echo "Cloning libpqxx \${LIBPQXX_VERSION}..."
git clone --quiet --depth 1 --branch "\${LIBPQXX_VERSION}" \
    "\${LIBPQXX_REPOSITORY}" "\${SOURCE_DIR}"

echo "Configuring libpqxx \${LIBPQXX_VERSION}..."
cmake -S "\${SOURCE_DIR}" -B "\${BUILD_DIR}" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr/local \
    -DBUILD_SHARED_LIBS=ON \
    -DSKIP_BUILD_TEST=ON

echo "Building libpqxx \${LIBPQXX_VERSION}..."
cmake --build "\${BUILD_DIR}" --parallel

if [[ "\${EUID}" -eq 0 ]]; then
    cmake --install "\${BUILD_DIR}"
    ldconfig
else
    if ! command -v sudo >/dev/null 2>&1; then
        echo "sudo is required to install libpqxx into /usr/local." >&2
        exit 1
    fi
    sudo cmake --install "\${BUILD_DIR}"
    sudo ldconfig
fi

export PKG_CONFIG_PATH="/usr/local/lib/pkgconfig\${PKG_CONFIG_PATH:+:\${PKG_CONFIG_PATH}}"
installed_version="$(pkg-config --modversion libpqxx)"
if [[ "\${installed_version}" != "\${LIBPQXX_VERSION}" ]]; then
    echo "Expected libpqxx \${LIBPQXX_VERSION}, found \${installed_version}." >&2
    exit 1
fi

echo "Installed and verified libpqxx \${installed_version}."
