# Shared base for custom toolchain images (Pico and others).
# Official ESP-IDF, Zephyr, and Yocto images do not use this base.
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    USERNAME=dev

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        cmake \
        curl \
        gdb-multiarch \
        git \
        ninja-build \
        pkg-config \
        python3 \
        python3-pip \
        python3-venv \
        sudo \
        udev \
        usbutils \
        wget \
        xz-utils \
        zsh \
        zsh-autosuggestions \
        zsh-syntax-highlighting \
        fzf \
        ranger \
        tio \
        btop \
        less \
        nano \
        just \
    && rm -rf /var/lib/apt/lists/*

# Install uv (isolated prototyping Python; do not use for toolchain envs)
RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && mv /root/.local/bin/uv /usr/local/bin/uv \
    && mv /root/.local/bin/uvx /usr/local/bin/uvx || true

ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

ENV USERNAME=${USERNAME} \
    USER_UID=${USER_UID} \
    USER_GID=${USER_GID} \
    JUST_INSIDE_CONTAINER=true

COPY --from=common setup-user.sh /opt/base-install-scripts/setup-user.sh
COPY --from=common setup-shell.sh /opt/base-install-scripts/setup-shell.sh
RUN chmod +x /opt/base-install-scripts/*.sh \
    && /opt/base-install-scripts/setup-user.sh \
    && WORKSPACE_LABEL=Base /opt/base-install-scripts/setup-shell.sh

WORKDIR /home/dev
USER ${USERNAME}
