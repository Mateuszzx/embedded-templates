# Canonical STM32 toolchain image → GHCR
#
# Compiler comes from uoohyo/stm32-cmake (STM32CubeCLT GNU tools only).
# CubeProgrammer and CubeMX are not copied into this image.
# Overlay adds OpenOCD, stlink, uv, and the shared zsh UX.

ARG STM32_CMAKE_TAG=1.21.0
FROM uoohyo/stm32-cmake:${STM32_CMAKE_TAG} AS cubeclt

FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    UV_SYSTEM_PYTHON=0 \
    USERNAME=dev

COPY --from=cubeclt /opt/st/stm32cubeclt/GNU-tools-for-STM32 /opt/st/stm32cubeclt/GNU-tools-for-STM32

ENV PATH="/opt/st/stm32cubeclt/GNU-tools-for-STM32/bin:${PATH}"

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        cmake \
        curl \
        gdb-multiarch \
        git \
        ninja-build \
        openocd \
        pkg-config \
        python3 \
        python3-pip \
        python3-venv \
        stlink-tools \
        sudo \
        udev \
        usbutils \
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

ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

ENV USERNAME=${USERNAME} \
    USER_UID=${USER_UID} \
    USER_GID=${USER_GID} \
    JUST_INSIDE_CONTAINER=true

COPY --from=common setup-user.sh /opt/stm32-install-scripts/setup-user.sh
COPY --from=common setup-shell.sh /opt/stm32-install-scripts/setup-shell.sh
RUN chmod +x /opt/stm32-install-scripts/*.sh \
    && /opt/stm32-install-scripts/setup-user.sh \
    && WORKSPACE_LABEL=STM32 /opt/stm32-install-scripts/setup-shell.sh

RUN arm-none-eabi-gcc --version \
    && cmake --version \
    && ninja --version \
    && openocd --version \
    && uv --version

WORKDIR /home/dev
USER ${USERNAME}
