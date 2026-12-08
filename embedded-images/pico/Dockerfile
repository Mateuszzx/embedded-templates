# Canonical toolchain image — published to GHCR by this repo's CI.
# Templates pull ghcr.io/<user>/pico-workspace:latest. They do not build on top of this file.
#
# Pico SDK + picotool + uv + shared zsh/fzf UX (same shell packages as STM32).
# Prototyping:  uv venv && uv add pyserial matplotlib && uv run …
# Never pip-install into the system/toolchain Python.

FROM ubuntu:24.04

# Keep picotool on the same release as the SDK.
ARG PICO_SDK_VERSION=2.3.1

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    PICO_SDK_PATH=/opt/pico-sdk \
    PICO_SDK_VERSION=${PICO_SDK_VERSION} \
    UV_SYSTEM_PYTHON=0 \
    USERNAME=dev

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        cmake \
        curl \
        gdb-multiarch \
        git \
        libusb-1.0-0 \
        libusb-1.0-0-dev \
        ninja-build \
        pkg-config \
        python3 \
        python3-pip \
        python3-venv \
        sudo \
        udev \
        usbutils \
        gcc-arm-none-eabi \
        binutils-arm-none-eabi \
        libnewlib-arm-none-eabi \
        libstdc++-arm-none-eabi-newlib \
        libstdc++-arm-none-eabi-dev \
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

RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && mv /root/.local/bin/uv /usr/local/bin/uv \
    && (mv /root/.local/bin/uvx /usr/local/bin/uvx || true) \
    && uv --version

RUN git clone --depth 1 --branch ${PICO_SDK_VERSION} \
        https://github.com/raspberrypi/pico-sdk.git ${PICO_SDK_PATH} \
    && git -C ${PICO_SDK_PATH} submodule update --init --depth 1

RUN git clone --depth 1 --branch ${PICO_SDK_VERSION} \
        https://github.com/raspberrypi/picotool.git /tmp/picotool \
    && cmake -S /tmp/picotool -B /tmp/picotool/build -DPICO_SDK_PATH=${PICO_SDK_PATH} \
    && cmake --build /tmp/picotool/build --parallel \
    && cmake --install /tmp/picotool/build \
    && rm -rf /tmp/picotool

ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

ENV USERNAME=${USERNAME} \
    USER_UID=${USER_UID} \
    USER_GID=${USER_GID} \
    JUST_INSIDE_CONTAINER=true

COPY --from=common setup-user.sh /opt/pico-install-scripts/setup-user.sh
COPY --from=common setup-shell.sh /opt/pico-install-scripts/setup-shell.sh
RUN chmod +x /opt/pico-install-scripts/*.sh \
    && EXTRA_CHOWN="${PICO_SDK_PATH}" /opt/pico-install-scripts/setup-user.sh \
    && WORKSPACE_LABEL=Pico /opt/pico-install-scripts/setup-shell.sh

RUN arm-none-eabi-gcc --version \
    && cmake --version \
    && ninja --version \
    && uv --version \
    && picotool version

WORKDIR /home/dev
USER ${USERNAME}
