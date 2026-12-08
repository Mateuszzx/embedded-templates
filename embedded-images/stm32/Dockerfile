# Canonical toolchain image — published to GHCR by this repo's CI.
# Templates pull ghcr.io/<user>/stm32-workspace:latest. They do not build on top of this file.
#
# STM32: uoohyo/stm32-cmake (CubeCLT: GNU tools, CubeProgrammer, CubeMX)
# + OpenOCD, stlink, uv, and the shared zsh/fzf UX.

ARG STM32_CMAKE_TAG=1.21.0
FROM uoohyo/stm32-cmake:${STM32_CMAKE_TAG}

USER root

# Upstream entrypoint only prints a banner. Templates set their own.
ENTRYPOINT []

ENV UV_SYSTEM_PYTHON=0 \
    USERNAME=dev

RUN apt-get update && apt-get install -y --no-install-recommends \
        curl \
        gdb-multiarch \
        git \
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
    && uv --version \
    && STM32_Programmer_CLI --version

WORKDIR /home/dev
USER ${USERNAME}
