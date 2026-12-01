FROM ubuntu:24.04 AS build

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        cmake \
        git \
        libpq-dev \
        pkg-config \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY scripts/install-libpqxx.sh /tmp/install-libpqxx.sh
RUN chmod +x /tmp/install-libpqxx.sh \
    && /tmp/install-libpqxx.sh

ENV PKG_CONFIG_PATH=/usr/local/lib/pkgconfig
COPY CMakeLists.txt ./
COPY include/ ./include/
COPY src/ ./src/
RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF \
    && cmake --build build --parallel \
    && install -D -m 0755 build/sis /usr/local/bin/sis

FROM ubuntu:24.04 AS runtime

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates libpq5 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /usr/local/lib/ /usr/local/lib/
COPY --from=build /usr/local/bin/sis /usr/local/bin/sis

RUN ldconfig \
    && groupadd --system sis \
    && useradd --system --gid sis --home-dir /nonexistent --shell /usr/sbin/nologin sis

USER sis
ENTRYPOINT ["/usr/local/bin/sis"]
