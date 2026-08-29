FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        cmake \
        pkg-config \
        libglew-dev \
        libglfw3-dev \
        libgl1-mesa-dev \
        libglu1-mesa-dev \
        libx11-dev \
        libxkbcommon-dev \
        libwayland-dev \
        libglm-dev \
        libassimp-dev \
        mesa-utils \
    && rm -rf /var/lib/apt/lists/*

ARG UID=1000
ARG GID=1000
RUN groupadd -g "${GID}" cg 2>/dev/null || true \
    && useradd -m -u "${UID}" -g "${GID}" -s /bin/bash cg 2>/dev/null || true

COPY shim/windows.h /opt/shim/windows.h
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh \
    && mkdir -p /build && chown -R "${UID}:${GID}" /build

USER ${UID}:${GID}
WORKDIR /projeto

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["build"]
