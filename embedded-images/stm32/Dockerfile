# Canonical STM32 toolchain image → GHCR
#
# Installers under cubeclt_download/ (local build; not committed):
#   stm32cubeclt_*-Lin-Deb-x86_64.sh.zip
#   SetupSTM32CubeMX-*-Lin-x86_64.zip
#   SetupSTM32CubeProgrammer_linux_64.zip
#   stm32cubemx2-*-X64-Linux-installer   (optional)
#
# GUI: forward DISPLAY via template docker-compose.

FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    UV_SYSTEM_PYTHON=0 \
    LICENSE_ALREADY_ACCEPTED=1 \
    STM32CUBECLT_PATH=/opt/st/stm32cubeclt \
    STM32CUBEMX_PATH=/opt/st/stm32cubemx \
    STM32CUBEPROG_PATH=/opt/st/stm32cubeprogrammer

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        cmake \
        curl \
        dbus-x11 \
        fonts-dejavu-core \
        gdb-multiarch \
        git \
        libasound2t64 \
        libfontconfig1 \
        libfreetype6 \
        libgbm1 \
        libgl1 \
        libglib2.0-0 \
        libgtk-3-0 \
        libwebkit2gtk-4.1-0 \
        libncurses6 \
        libnss3 \
        libusb-1.0-0 \
        libx11-6 \
        libxext6 \
        libxi6 \
        libxkbcommon0 \
        libxrandr2 \
        libxrender1 \
        libxtst6 \
        libxml2 \
        net-tools \
        ninja-build \
        openocd \
        pkg-config \
        python3 \
        python3-pip \
        python3-venv \
        stlink-tools \
        sudo \
        udev \
        unzip \
        usbutils \
        wget \
        xauth \
        x11-apps \
        xz-utils \
        zip \
        gcc-arm-none-eabi \
        binutils-arm-none-eabi \
        libnewlib-arm-none-eabi \
        # Interactive UX
        zsh \
        zsh-autosuggestions \
        zsh-syntax-highlighting \
        fzf \
        ranger \
        tio \
        btop \
        less \
        nano \
        locales \
    && locale-gen en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && mv /root/.local/bin/uv /usr/local/bin/uv \
    && (mv /root/.local/bin/uvx /usr/local/bin/uvx || true) \
    && uv --version

COPY install/ /opt/st-install-scripts/
COPY --from=common setup-shell.sh /opt/st-install-scripts/setup-shell.sh
RUN chmod +x /opt/st-install-scripts/*.sh \
    && printf '%s\n' '#!/bin/sh' 'exit 0' > /usr/local/bin/net \
    && chmod +x /usr/local/bin/net

COPY cubeclt_download/ /tmp/st-installers/

RUN /opt/st-install-scripts/install-cubeclt.sh
RUN /opt/st-install-scripts/install-cubemx.sh
RUN /opt/st-install-scripts/install-programmer.sh
RUN /opt/st-install-scripts/install-cubemx2.sh
RUN /opt/st-install-scripts/link-tools.sh

ENV PATH="/opt/st/stm32cubeclt/GNU-tools-for-STM32/bin:/opt/st/stm32cubeclt/STM32CubeProgrammer/bin:/opt/st/stm32cubeclt/STLink-gdb-server/bin:/opt/st/stm32cubeprogrammer/bin:/opt/st/stm32cubemx:${PATH}"

ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

ENV USERNAME=${USERNAME} \
    USER_UID=${USER_UID} \
    USER_GID=${USER_GID}

RUN /opt/st-install-scripts/setup-user.sh
RUN WORKSPACE_LABEL=STM32 /opt/st-install-scripts/setup-shell.sh

# Smoke checks as root (tools on PATH); switch user last
RUN arm-none-eabi-gcc --version \
    && cmake --version \
    && openocd --version \
    && uv --version \
    && (command -v STM32_Programmer_CLI >/dev/null && STM32_Programmer_CLI --version || echo "STM32_Programmer_CLI: missing") \
    && (command -v STM32CubeProgrammer >/dev/null && echo "STM32CubeProgrammer GUI: present" || echo "STM32CubeProgrammer GUI: missing") \
    && (command -v STM32CubeMX >/dev/null && echo "STM32CubeMX: present" || echo "STM32CubeMX: missing") \
    && (command -v ST-LINK_gdbserver >/dev/null && echo "ST-LINK_gdbserver: present" || echo "ST-LINK_gdbserver: missing") \
    && (test -x /opt/st/stm32cubeprogrammer/bin/STM32CubeProgrammer && echo "Programmer GUI binary: OK" || echo "Programmer GUI binary: MISSING") \
    && (ldconfig -p | grep -q libwebkit2gtk-4.1 && echo "libwebkit2gtk-4.1: OK" || echo "libwebkit2gtk-4.1: missing")

WORKDIR /workspaces
USER ${USERNAME}
