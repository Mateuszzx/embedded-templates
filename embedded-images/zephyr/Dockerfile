# Canonical toolchain image — published to GHCR by this repo's CI.
# Templates pull ghcr.io/<user>/zephyr-workspace:latest. They do not build on top of this file.
#
# Slim Zephyr image (~3 GB instead of ~24 GB for ghcr.io/zephyrproject-rtos/zephyr-build).
#
# The official zephyr-build image is huge because it ships EVERY Zephyr SDK
# toolchain (~14 GB), LLVM/clang, i386 multilib, FVP/Renode/Hexagon/TriCore
# simulators and the full CI Python environment. This image instead installs:
#   - Zephyr SDK 1.0.x "minimal" + only the toolchains in ZEPHYR_TOOLCHAINS
#     (default: ARM for STM32/Nordic, x86_64 for qemu_x86 smoke tests)
#   - SDK host tools (OpenOCD, QEMU, dtc, ...)
#   - west + Zephyr's base Python requirements in /opt/python/venv
#   - Flash tools: nrfutil + J-Link (Nordic), STM32CubeProgrammer + OpenOCD +
#     st-flash + pyocd (STM32), esptool (ESP)
#   - uv + shared zsh/fzf UX
#
# Need another architecture? Rebuild with e.g.
#   --build-arg ZEPHYR_TOOLCHAINS="arm-zephyr-eabi riscv64-zephyr-elf"

# STM32CubeProgrammer is copied from the same image the STM32 stack uses.
ARG STM32_CMAKE_TAG=1.21.0
FROM uoohyo/stm32-cmake:${STM32_CMAKE_TAG} AS cubeprog

FROM ubuntu:24.04

ARG ZEPHYR_SDK_VERSION=1.0.1
# Space separated list of SDK toolchains (see `setup.sh -h` for names).
ARG ZEPHYR_TOOLCHAINS="arm-zephyr-eabi x86_64-zephyr-elf"
# Zephyr tag used only to pin the Python requirements baked into the image.
# `west packages pip --install` inside the workspace can top these up.
ARG ZEPHYR_REQS_REF=v4.5.0-rc1
ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    UV_SYSTEM_PYTHON=0 \
    USERNAME=${USERNAME} \
    USER_UID=${USER_UID} \
    USER_GID=${USER_GID} \
    ZEPHYR_SDK_INSTALL_DIR=/opt/toolchains/zephyr-sdk-${ZEPHYR_SDK_VERSION} \
    ZEPHYR_TOOLCHAIN_VARIANT=zephyr \
    NRFUTIL_HOME=/opt/nordic/nrfutil \
    JUST_INSIDE_CONTAINER=true

# Prepend flash tools. West/pip tools come from the venv.
ENV PATH=/opt/python/venv/bin:/opt/SEGGER/JLink:/opt/st/stm32cubeclt/STM32CubeProgrammer/bin:/opt/toolchains/zephyr-sdk-${ZEPHYR_SDK_VERSION}/hosttools/sysroots/x86_64-pokysdk-linux/usr/bin:/usr/local/bin:/usr/local/sbin:/usr/sbin:/usr/bin:/sbin:/bin

USER root

# Zephyr "Getting Started" packages, plus the Ubuntu set that
# Workbench for Zephyr's Install Host Tools runs via sudo apt-get
# (scripts/hosttools/install.sh): SDL2, hidapi, Python tk/setuptools/wheel,
# and gcc/g++ multilib. i386 is required for the multilib packages.
# libglib/libgssapi: STM32CubeProgrammer CLI runtime.
RUN dpkg --add-architecture i386 \
    && apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        ccache \
        cmake \
        curl \
        device-tree-compiler \
        dfu-util \
        file \
        g++-multilib \
        gcc-multilib \
        git \
        gperf \
        libglib2.0-0t64 \
        libgssapi-krb5-2 \
        libhidapi-hidraw0 \
        libhidapi-libusb0 \
        libmagic1 \
        libsdl2-dev \
        libusb-1.0-0 \
        lsb-release \
        ninja-build \
        openssh-client \
        pkg-config \
        python3 \
        python3-dev \
        python3-pip \
        python3-setuptools \
        python3-tk \
        python3-venv \
        python3-wheel \
        stlink-tools \
        sudo \
        udev \
        unzip \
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

RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && mv /root/.local/bin/uv /usr/local/bin/uv \
    && (mv /root/.local/bin/uvx /usr/local/bin/uvx || true) \
    && uv --version

# Zephyr SDK: minimal tarball (~70 MB) + selected toolchains + host tools.
# No `setup.sh -c`: ZEPHYR_SDK_INSTALL_DIR is exported, so the CMake package
# registry in ~/.cmake is not needed (and would be per-user anyway).
RUN set -eux; \
    mkdir -p /opt/toolchains; cd /opt/toolchains; \
    curl -fsSL -o sdk.tar.xz \
      "https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v${ZEPHYR_SDK_VERSION}/zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64_minimal.tar.xz"; \
    tar xf sdk.tar.xz; rm sdk.tar.xz; \
    targs=""; for t in ${ZEPHYR_TOOLCHAINS}; do targs="$targs -t $t"; done; \
    "zephyr-sdk-${ZEPHYR_SDK_VERSION}/setup.sh" ${targs} -h; \
    rm -rf /root/.cache /tmp/*; \
    du -sh "zephyr-sdk-${ZEPHYR_SDK_VERSION}"

# west + Zephyr base requirements in a venv (same path as zephyr-build).
RUN set -eux; \
    python3 -m venv /opt/python/venv; \
    /opt/python/venv/bin/pip install --no-cache-dir --upgrade pip setuptools wheel; \
    curl -fsSL -o /tmp/requirements-base.txt \
      "https://raw.githubusercontent.com/zephyrproject-rtos/zephyr/${ZEPHYR_REQS_REF}/scripts/requirements-base.txt"; \
    /opt/python/venv/bin/pip install --no-cache-dir \
      -r /tmp/requirements-base.txt \
      west \
      'esptool>=5.0.2' \
      pyocd \
      nrf-regtool \
      GitPython; \
    rm -f /tmp/requirements-base.txt; \
    /opt/python/venv/bin/west --version

# STM32CubeProgrammer (west flash -r stm32cubeprogrammer).
COPY --from=cubeprog /opt/st/stm32cubeclt/STM32CubeProgrammer /opt/st/stm32cubeclt/STM32CubeProgrammer

COPY install/ /opt/zephyr-install-scripts/flash/
COPY --from=common setup-user.sh /opt/zephyr-install-scripts/setup-user.sh
COPY --from=common setup-shell.sh /opt/zephyr-install-scripts/setup-shell.sh
RUN chmod +x /opt/zephyr-install-scripts/*.sh /opt/zephyr-install-scripts/flash/*.sh \
    && /opt/zephyr-install-scripts/flash/install-nrf-tools.sh \
    && /opt/zephyr-install-scripts/flash/install-jlink.sh \
    && /opt/zephyr-install-scripts/flash/install-stm-tools.sh \
    && /opt/zephyr-install-scripts/setup-user.sh \
    && WORKSPACE_LABEL=Zephyr /opt/zephyr-install-scripts/setup-shell.sh

# Fail the build early if a toolchain or flash tool is missing.
RUN "${ZEPHYR_SDK_INSTALL_DIR}/arm-zephyr-eabi/bin/arm-zephyr-eabi-gcc" --version | head -1 \
    && west --version && cmake --version | head -1 && ninja --version \
    && openocd --version 2>&1 | head -1 \
    && nrfutil --version && nrfutil list | head -5 \
    && JLinkExe -NoGui 1 -CommandFile /dev/null 2>&1 | head -1 \
    && STM32_Programmer_CLI --version | grep -i 'version' | head -1 \
    && st-flash --version \
    && pyocd --version \
    && esptool version | head -1

WORKDIR /home/dev
USER ${USERNAME}
