# Canonical toolchain image — published to GHCR by this repo's CI.
# Templates use a thin overlay Dockerfile FROM this image.

#
# Pico SDK workspace + uv for Python prototyping.
# Prototyping:  uv venv && uv add pyserial matplotlib && uv run …
# Never pip-install into the system/toolchain Python.

FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    PICO_SDK_PATH=/opt/pico-sdk \
    PICO_SDK_VERSION=2.1.1 \
    UV_SYSTEM_PYTHON=0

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
        wget \
        xz-utils \
        gcc-arm-none-eabi \
        binutils-arm-none-eabi \
        libnewlib-arm-none-eabi \
    && rm -rf /var/lib/apt/lists/*

RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && mv /root/.local/bin/uv /usr/local/bin/uv \
    && (mv /root/.local/bin/uvx /usr/local/bin/uvx || true) \
    && uv --version

RUN git clone --depth 1 --branch ${PICO_SDK_VERSION} \
        https://github.com/raspberrypi/pico-sdk.git ${PICO_SDK_PATH} \
    && git -C ${PICO_SDK_PATH} submodule update --init --depth 1

RUN git clone --depth 1 --branch 2.1.1 https://github.com/raspberrypi/picotool.git /tmp/picotool \
    && cmake -S /tmp/picotool -B /tmp/picotool/build -DPICO_SDK_PATH=${PICO_SDK_PATH} \
    && cmake --build /tmp/picotool/build --parallel \
    && cmake --install /tmp/picotool/build \
    && rm -rf /tmp/picotool

ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

RUN groupadd --gid ${USER_GID} ${USERNAME} \
    && useradd --uid ${USER_UID} --gid ${USER_GID} -m ${USERNAME} \
    && echo "${USERNAME} ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME} \
    && chown -R ${USERNAME}:${USERNAME} ${PICO_SDK_PATH}

WORKDIR /workspaces
USER ${USERNAME}

RUN arm-none-eabi-gcc --version && cmake --version && uv --version
