FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential ca-certificates cmake libpq-dev libpqxx-dev pkg-config \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY CMakeLists.txt ./
COPY include/ ./include/
COPY src/ ./src/
RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF \
    && cmake --build build --parallel \
    && install -D -m 0755 build/sis /usr/local/bin/sis

RUN groupadd --system sis && useradd --system --gid sis --home-dir /nonexistent --shell /usr/sbin/nologin sis
USER sis
ENTRYPOINT ["/usr/local/bin/sis"]
